{
  config,
  pkgs,
  ...
}:
let
  cfg = config.homelab;
  username = config.meta.username;
  inherit (cfg.lib) appUrl effectiveHost;

  forgejoHost = effectiveHost cfg.apps.forgejo;
  forgejoUrl = appUrl cfg.apps.forgejo;
  sshPort = 2222;

  themeCss = pkgs.fetchzip {
    url = "https://github.com/whereareiam/forgejo-github-theme/releases/download/1.7.0/theme-github-base.tar.gz";
    stripRoot = false;
    hash = "sha256-d/Dv6ajKcpgscCT4rdPxwn8EfEuTv3GIZZI/ciFxWFY=";
  };
in
{
  homelab.apps.forgejo = {
    expose = {
      mode = "public";
      host = "git";
      targetService = "web";
    };

    services.web = {
      enable = true;
      image = "codeberg.org/forgejo/forgejo:17.0.2-rootless@sha256:39362ab93a94c0c9b8b330d2a877ddbb3f02fa8c0cba1b8d686d437b39f36a04";
      port = 3000;
      ports = [ "${toString sshPort}:2222" ];
      dependsOn.db.condition = "service_healthy";

      helpers.timezone = true;

      extraServiceConfig = {
        security_opt = [ "no-new-privileges:true" ];
        stop_grace_period = "30s";
      };

      environment = {
        FORGEJO____APP_NAME = "Forgejo";

        FORGEJO__server__DOMAIN = forgejoHost;
        FORGEJO__server__ROOT_URL = "${forgejoUrl}/";
        FORGEJO__server__LANDING_PAGE = "explore";
        FORGEJO__server__SSH_DOMAIN = forgejoHost;
        FORGEJO__server__SSH_PORT = toString sshPort;
        FORGEJO__server__SSH_LISTEN_PORT = toString sshPort;
        FORGEJO__server__LFS_START_SERVER = "true";

        FORGEJO__database__DB_TYPE = "postgres";
        FORGEJO__database__HOST = "db:5432";
        FORGEJO__database__NAME = "forgejo";
        FORGEJO__database__USER = "forgejo";

        FORGEJO__security__INSTALL_LOCK = "true";
        FORGEJO__security__REVERSE_PROXY_TRUSTED_PROXIES = "127.0.0.0/8,::1/128,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16";

        FORGEJO__session__COOKIE_SECURE = "true";

        FORGEJO__service__ALLOW_ONLY_EXTERNAL_REGISTRATION = "true";
        FORGEJO__service__ENABLE_INTERNAL_SIGNIN = "false";
        FORGEJO__service__ENABLE_NOTIFY_MAIL = "true";

        FORGEJO__oauth2_client__ENABLE_AUTO_REGISTRATION = "true";
        FORGEJO__oauth2_client__UPDATE_AVATAR = "true";

        FORGEJO__actions__ENABLED = "false";
        FORGEJO__indexer__REPO_INDEXER_ENABLED = "true";

        FORGEJO__repository__DEFAULT_PRIVATE = "private";
        FORGEJO__repository__ENABLE_PUSH_CREATE_USER = "true";
        FORGEJO__repository__ENABLE_PUSH_CREATE_ORG = "true";
        FORGEJO__repository__DISABLED_REPO_UNITS = "repo.actions";

        FORGEJO__ui__DEFAULT_THEME = "github-auto";
        FORGEJO__ui__THEMES = "github-auto";

        FORGEJO__picture__DISABLE_GRAVATAR = "true";
        FORGEJO__other__SHOW_FOOTER_VERSION = "false";

        FORGEJO__mailer__ENABLED = "true";
        FORGEJO__mailer__PROTOCOL = cfg.lib.smtpSecurityMapped {
          starttls = "smtp+starttls";
          forceTls = "smtps";
          off = "smtp";
        };
      }
      // cfg.lib.smtpEnv {
        hostVar = "FORGEJO__mailer__SMTP_ADDR";
        portVar = "FORGEJO__mailer__SMTP_PORT";
        fromVar = "FORGEJO__mailer__FROM";
        usernameVar = "FORGEJO__mailer__USER";
      };

      environmentFiles = [ config.sops.templates."forgejo-web.env".path ];

      volumes = [
        {
          type = "bind";
          source = "data";
          target = "/var/lib/gitea";
          owner = username;
          group = "users";
        }
        {
          type = "bind";
          source = "${themeCss}";
          target = "/var/lib/gitea/custom/public/assets/css";
          readOnly = true;
        }
      ];

      healthcheck = {
        test = [
          "CMD"
          "curl"
          "-fsS"
          "http://127.0.0.1:3000/api/healthz"
        ];
        interval = "30s";
        timeout = "5s";
        retries = 5;
        startPeriod = "30s";
      };
    };

    services.db = {
      enable = true;
      image = "docker.io/library/postgres:18-alpine@sha256:0115267ab5a509022df9319c77be365cef335adb71556c75f60f5360ee247e71";

      environment = {
        POSTGRES_DB = "forgejo";
        POSTGRES_USER = "forgejo";
      };

      environmentFiles = [ config.sops.templates."forgejo-db.env".path ];

      volumes = [
        {
          type = "bind";
          source = "db";
          target = "/var/lib/postgresql";
        }
      ];

      healthcheck = {
        test = [
          "CMD"
          "pg_isready"
          "-U"
          "forgejo"
          "-d"
          "forgejo"
        ];
        interval = "10s";
        timeout = "5s";
        retries = 10;
        startPeriod = "20s";
      };
    };
  };

  networking.firewall.allowedTCPPorts = [ sshPort ];
}
