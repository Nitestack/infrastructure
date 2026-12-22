{
  config,
  ...
}:
let
  cfg = config.homelab;
  inherit (cfg.lib) appUrl;
in
{
  homelab.apps.pocket-id = {
    expose = {
      mode = "public";
      host = "id";
    };

    services.web = {
      image = "pocketid/pocket-id:v3.3.0@sha256:61e663242502fd0db1207219b3837ac08e6cfa3b82c5391b22852a5fd758aa75";
      port = 1411;

      environment = {
        ANALYTICS_DISABLED = "true";
        APP_URL = appUrl cfg.apps.pocket-id;
        TRUST_PROXY = "true";
        UI_CONFIG_DISABLED = "true";
        EMAILS_VERIFIED = "true";
        ALLOW_USER_SIGNUPS = "disabled";
        HOME_PAGE_URL = "/settings/apps";
        # v3 needs an explicit mail switch while UI_CONFIG_DISABLED is set.
        SMTP_ENABLED = "true";
      }
      // cfg.lib.smtpEnv {
        hostVar = "SMTP_HOST";
        portVar = "SMTP_PORT";
        fromVar = "SMTP_FROM";
        usernameVar = "SMTP_USER";
      }
      // {
        SMTP_TLS = cfg.lib.smtpSecurityMapped {
          starttls = "starttls";
          forceTls = "tls";
          off = "none";
        };
      };

      environmentFiles = [
        config.sops.templates."pocket-id.env".path
      ];

      # v3 runs as 65532:65532 and no longer fixes ownership itself. Files
      # written by v2 need a one-time `chown -R`; see docs/homestation-pocket-id.md.
      volumes = [
        {
          source = "data";
          target = "/app/data";
          owner = "65532";
          group = "65532";
        }
        {
          # Regenerable: GeoLite database, default avatars, upgrade tool.
          source = "cache";
          target = "/app/cache";
          owner = "65532";
          group = "65532";
        }
      ];

      healthcheck = {
        test = [
          "CMD"
          "/app/pocket-id"
          "healthcheck"
        ];
        interval = "1m30s";
        timeout = "5s";
        retries = 2;
        startPeriod = "10s";
      };
    };
  };
}
