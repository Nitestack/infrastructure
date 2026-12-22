{
  config,
  lib,
  ...
}:
let
  cfg = config.homelab;
  inherit (cfg.lib) appUrl;

  appUrlVars =
    lib.mapAttrs'
      (envPrefix: appName: lib.nameValuePair "${envPrefix}_URL" (appUrl cfg.apps.${appName}))
      {
        AUDIOMUSE_AI = "audiomuse-ai";
        ADVENTURE_LOG = "adventure-log";
        BESZEL = "beszel";
        BOOKORBIT = "bookorbit";
        ENTE_AUTH = "ente";
        FLOPPY = "floppy";
        FORGEJO = "forgejo";
        FRESHRSS = "freshrss";
        GLANCE = "glance";
        HOME_ASSISTANT = "home-assistant";
        IMMICH = "immich";
        IT_TOOLS = "it-tools";
        NAVIDROME = "navidrome";
        NEXTCLOUD = "nextcloud";
        PAPERLESS = "paperless";
        POCKET_ID = "pocket-id";
        PROWLARR = "prowlarr";
        RDTCLIENT = "rdtclient";
        SHELFMARK = "shelfmark";
        VAULTWARDEN = "vaultwarden";
        WEALTHFOLIO = "wealthfolio";
      };

  secretMounts =
    map
      (name: {
        source = config.sops.templates.${name}.path;
        target = "/run/secrets/${lib.replaceStrings [ "-" ] [ "_" ] name}";
        readOnly = true;
      })
      [
        "glance-user"
        "glance-password-hash"
        "glance-secret"
        "glance-github-api-token"
      ];
in
{
  homelab.apps.glance = {
    expose = {
      mode = "public";
      host = "dash";
    };

    services.web = {
      image = "glanceapp/glance:v0.8.8@sha256:4d7445bc7971836858ffddee5d7501f1efbabb6e694a45b1dde1a789bb1943bb";
      port = 8080;

      environment = appUrlVars // {
        ADGUARD_HOME_URL = "https://dns.${cfg.domain}";
        # No backing homelab.apps entry exists for this service; keep the manual host.
        ZEROBYTE_URL = "https://backup.${cfg.domain}";
      };

      volumes = [
        {
          source = "${./.}";
          target = "/app/config";
          readOnly = true;
        }
        {
          source = "/var/run/docker.sock";
          target = "/var/run/docker.sock";
          readOnly = true;
        }
      ]
      ++ secretMounts;
    };
  };
}
