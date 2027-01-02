{
  config,
  ...
}:
let
  cfg = config.homelab;
  username = config.meta.username;
  inherit (cfg.lib) appUrl;
in
{
  homelab.apps.paperless = {
    expose = {
      mode = "public";
      host = "docs";
      targetService = "web";
    };

    services.web = {
      image = "ghcr.io/paperless-ngx/paperless-ngx:3.6.3@sha256:51992fd0d2b070a52c55b389025ee13d80991f05828f3c07b360e15d6a58b517";
      port = 8000;
      dependsOn = {
        redis.condition = "service_healthy";
        db.condition = "service_healthy";
        gotenberg = { };
        tika = { };
      };

      helpers.timezone = true;

      environment = {
        USERMAP_UID = cfg.lib.userUid;
        USERMAP_GID = cfg.lib.userGid;
        PAPERLESS_URL = appUrl cfg.apps.paperless;
        PAPERLESS_TIME_ZONE = config.time.timeZone;
        PAPERLESS_DBENGINE = "postgresql";
        PAPERLESS_DBHOST = "db";
        PAPERLESS_DBNAME = "paperless";
        PAPERLESS_DBUSER = "paperless";
        PAPERLESS_REDIS = "redis://redis:6379";
        PAPERLESS_TIKA_ENABLED = "true";
        PAPERLESS_TIKA_ENDPOINT = "http://tika:9998";
        PAPERLESS_TIKA_GOTENBERG_ENDPOINT = "http://gotenberg:3000";
        PAPERLESS_OCR_LANGUAGE = "deu+eng+vie";
        PAPERLESS_OCR_LANGUAGES = "vie";
        PAPERLESS_SEARCH_LANGUAGE = "de";
        PAPERLESS_AI_ENABLED = "false";
        PAPERLESS_ACCOUNT_ALLOW_SIGNUPS = "false";
        PAPERLESS_APPS = "allauth.socialaccount.providers.openid_connect";
        PAPERLESS_DISABLE_REGULAR_LOGIN = "true";
        PAPERLESS_REDIRECT_LOGIN_TO_SSO = "true";
        PAPERLESS_SOCIAL_AUTO_SIGNUP = "true";
        PAPERLESS_SOCIALACCOUNT_ALLOW_SIGNUPS = "true";
        PAPERLESS_ACCOUNT_EMAIL_VERIFICATION = "none";
        PAPERLESS_EMAIL_USE_TLS = cfg.lib.smtpSecurityMapped {
          starttls = "true";
          forceTls = "false";
          off = "false";
        };
        PAPERLESS_EMAIL_USE_SSL = cfg.lib.smtpSecurityMapped {
          starttls = "false";
          forceTls = "true";
          off = "false";
        };
      }
      // cfg.lib.smtpEnv {
        hostVar = "PAPERLESS_EMAIL_HOST";
        portVar = "PAPERLESS_EMAIL_PORT";
        usernameVar = "PAPERLESS_EMAIL_HOST_USER";
        fromVar = "PAPERLESS_EMAIL_FROM";
      };

      environmentFiles = [
        config.sops.templates."paperless-web.env".path
        config.sops.templates."paperless-oidc.env".path
      ];

      volumes = [
        {
          source = "data";
          target = "/usr/src/paperless/data";
          owner = username;
          group = "users";
        }
        {
          source = "media";
          target = "/usr/src/paperless/media";
          owner = username;
          group = "users";
        }
      ];
    };

    services.db = {
      image = "docker.io/library/postgres:18-alpine";

      environment = {
        POSTGRES_DB = "paperless";
        POSTGRES_USER = "paperless";
      };

      environmentFiles = [ config.sops.templates."paperless-db.env".path ];

      volumes = [
        {
          source = "db";
          target = "/var/lib/postgresql";
        }
      ];

      healthcheck = cfg.lib.pgHealthcheck "paperless" "paperless";
    };

    # Task queue only; Paperless re-queues work on restart, so no persistence.
    services.redis = {
      image = "docker.io/valkey/valkey:9-alpine";
      command = [
        "valkey-server"
        "--save"
        ""
        "--appendonly"
        "no"
      ];

      healthcheck = {
        test = [
          "CMD"
          "valkey-cli"
          "ping"
        ];
        interval = "10s";
        timeout = "3s";
        retries = 10;
      };
    };

    services.gotenberg = {
      image = "docker.io/gotenberg/gotenberg:8.40";
      command = [
        "gotenberg"
        "--chromium-disable-javascript=true"
        "--chromium-allow-list=^file:///tmp/.*"
      ];
    };

    services.tika = {
      image = "docker.io/apache/tika:3.4.0.0";
    };
  };
}
