{
  config,
  ...
}:
let
  cfg = config.homelab;
  inherit (cfg.lib) appUrl;
in
{
  homelab.apps.floppy = {
    expose = {
      mode = "public";
      host = "track";
      targetService = "web";
    };

    services.web = {
      enable = true;
      containerName = "floppy";
      image = "ghcr.io/dannyvfilms/floppy:26.12.10@sha256:df04ef1417a176eb86ff3a0e5c875c4fe167f997003c1772fd9073a19e84255e";
      port = 8000;
      dependsOn.redis.condition = "service_healthy";

      helpers.timezone = true;

      environment = {
        URLS = appUrl cfg.apps.floppy;
        DEBUG = "False";
        DEMO_ACCOUNT_ENABLED = "False";
        # Disable after the first Floppy account has been created.
        REGISTRATION = "True";
        SOCIAL_PROVIDERS = "allauth.socialaccount.providers.openid_connect";
        SOCIALACCOUNT_ONLY = "True";
        REDIRECT_LOGIN_TO_SSO = "True";
        REDIS_URL = "redis://redis:6379";
        USE_X_FORWARDED = "True";
        USE_X_FORWARDED_PROTO = "True";
      };

      environmentFiles = [ config.sops.templates."floppy.env".path ];

      volumes = [
        {
          type = "bind";
          source = "db";
          target = "/floppy/db";
        }
        {
          type = "bind";
          source = "backups";
          target = "/floppy/backups";
        }
      ];
    };

    services.redis = {
      enable = true;
      containerName = "floppy-redis";
      image = "redis:8-alpine@sha256:7c001f908c1ff6b7cb87fabf75dce17abea4de0f4a4a1e26d94a43a7c2a4ddb2";
      command = [
        "redis-server"
        "--appendonly"
        "yes"
        "--save"
        ""
        "--maxmemory"
        "256mb"
        "--maxmemory-policy"
        "volatile-lru"
      ];
      healthcheck = {
        test = [
          "CMD"
          "redis-cli"
          "ping"
        ];
        interval = "10s";
        timeout = "3s";
        retries = 10;
      };

      volumes = [
        {
          type = "volume";
          volume = "redis_data";
          target = "/data";
        }
      ];
    };
  };
}
