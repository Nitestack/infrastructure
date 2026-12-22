{
  config,
  flake,
  lib,
  ...
}:
let
  inherit (flake.inputs) self;
  inherit (config.sops) placeholder;
  inherit (config.homelab.lib) appUrl;

  mkSecrets =
    file: entries:
    lib.mapAttrs' (
      name: key:
      lib.nameValuePair name {
        inherit key;
        sopsFile = self + /secrets/hosts/homestation/${file}.yaml;
      }
    ) entries;

  mkSimpleSecrets =
    file: keys:
    mkSecrets file (lib.listToAttrs (map (k: lib.nameValuePair "${file}/${baseNameOf k}" k) keys));

  mkEnv = vars: {
    content =
      lib.concatStringsSep "\n" (lib.mapAttrsToList (k: secret: "${k}=${placeholder.${secret}}") vars)
      + "\n";
  };

  mkRaw = secret: {
    content = "${placeholder.${secret}}\n";
  };

  mkPocketIdOidcJson =
    clientIdSecret: clientSecretSecret:
    builtins.toJSON {
      openid_connect = {
        OAUTH_PKCE_ENABLED = true;
        APPS = [
          {
            provider_id = "pocketid";
            name = "Pocket ID";
            client_id = placeholder.${clientIdSecret};
            secret = placeholder.${clientSecretSecret};
            settings.server_url = "${appUrl config.homelab.apps.pocket-id}/.well-known/openid-configuration";
          }
        ];
      };
    };
in
{
  config.sops = {
    secrets =
      mkSecrets "infra" {
        "cloudflared/credentials" = "cloudflared/credentials";
        "cloudflared/certificate" = "cloudflared/certificate";
        "smtp/password" = "smtp/password";
        "caddy/cloudflare-api-token" = "cloudflare/api-token";
        "glance/github-api-token" = "github/api-token";
        "navidrome/lastfm-key" = "lastfm/key";
        "navidrome/lastfm-secret" = "lastfm/secret";
        "hardcover/api-key" = "hardcover/api-key";
      }
      // mkSimpleSecrets "backup" [
        "restic-password"
        "offsite-restic-password"
        "onedrive-rclone-config"
      ]
      // mkSimpleSecrets "pocket-id" [
        "encryption-key"
        "maxmind-license-key"
      ]
      // mkSimpleSecrets "beets" [ "lastfm-key" ]
      // mkSimpleSecrets "glance" [
        "user"
        "password-hash"
        "secret"
      ]
      // mkSimpleSecrets "beszel" [
        "email"
        "password"
        "agent-token"
        "agent-key"
      ]
      // mkSecrets "bookorbit" {
        "bookorbit/db-password" = "postgres/password";
        "bookorbit/jwt-secret" = "jwt-secret";
        "bookorbit/setup-bootstrap-token" = "setup-bootstrap-token";
      }
      // mkSimpleSecrets "adventure-log" [
        "db-password"
        "secret-key"
        "admin-password"
      ]
      // mkSimpleSecrets "ente" [
        "db-password"
        "jwt-secret"
      ]
      // mkSimpleSecrets "immich" [ "db-password" ]
      // mkSimpleSecrets "paperless" [
        "db-password"
        "secret-key"
        "oidc-client-id"
        "oidc-client-secret"
      ]
      // mkSimpleSecrets "floppy" [
        "secret-key"
        "oidc-client-id"
        "oidc-client-secret"
      ]
      // mkSimpleSecrets "forgejo" [
        "db-password"
        "secret-key"
      ]
      // mkSecrets "shelfmark" {
        "shelfmark/prowlarr-api-key" = "prowlarr/api-key";
        "shelfmark/oidc-client-id" = "oidc-client-id";
        "shelfmark/oidc-client-secret" = "oidc-client-secret";
        "shelfmark/rdtclient-username" = "rdtclient/username";
        "shelfmark/rdtclient-password" = "rdtclient/password";
      }
      // mkSimpleSecrets "wealthfolio" [
        "secret-key"
        "password-hash"
        "oidc-client-id"
        "oidc-client-secret"
      ]
      // mkSecrets "vikunja" {
        "vikunja/service-secret" = "vikunja/service-secret";
      }
      // mkSimpleSecrets "audiomuse-ai" [ "db-password" ]
      // mkSimpleSecrets "obsidian-livesync" [ "db-password" ]
      // mkSimpleSecrets "home-assistant" [
        "latitude"
        "longitude"
        "elevation"
      ];

    templates = {
      "caddy.env" = mkEnv { CLOUDFLARE_API_TOKEN = "caddy/cloudflare-api-token"; };
      "vaultwarden-smtp.env" = mkEnv { SMTP_PASSWORD = "smtp/password"; };
      "pocket-id.env" = mkEnv {
        MAXMIND_LICENSE_KEY = "pocket-id/maxmind-license-key";
        ENCRYPTION_KEY = "pocket-id/encryption-key";
        SMTP_PASSWORD = "smtp/password";
      };
      "glance-user" = mkRaw "glance/user";
      "glance-password-hash" = mkRaw "glance/password-hash";
      "glance-secret" = mkRaw "glance/secret";
      "glance-github-api-token" = mkRaw "glance/github-api-token";
      "beszel-hub.env" = mkEnv {
        USER_EMAIL = "beszel/email";
        USER_PASSWORD = "beszel/password";
      };
      "beszel-agent.env" = mkEnv {
        TOKEN = "beszel/agent-token";
        KEY = "beszel/agent-key";
      };
      "adventure-log-db.env" = mkEnv { POSTGRES_PASSWORD = "adventure-log/db-password"; };
      "adventure-log-server.env" = mkEnv {
        POSTGRES_PASSWORD = "adventure-log/db-password";
        SECRET_KEY = "adventure-log/secret-key";
        DJANGO_ADMIN_PASSWORD = "adventure-log/admin-password";
        EMAIL_HOST_PASSWORD = "smtp/password";
      };
      "navidrome.env" = mkEnv {
        ND_LASTFM_APIKEY = "navidrome/lastfm-key";
        ND_LASTFM_SECRET = "navidrome/lastfm-secret";
      };
      "bookorbit-app.env" = mkEnv {
        POSTGRES_PASSWORD = "bookorbit/db-password";
        JWT_SECRET = "bookorbit/jwt-secret";
        SETUP_BOOTSTRAP_TOKEN = "bookorbit/setup-bootstrap-token";
      };
      "bookorbit-db.env" = mkEnv { POSTGRES_PASSWORD = "bookorbit/db-password"; };
      "ente.env" = mkEnv { POSTGRES_PASSWORD = "ente/db-password"; };
      "immich.env" = mkEnv { DB_PASSWORD = "immich/db-password"; };
      "paperless-db.env" = mkEnv { POSTGRES_PASSWORD = "paperless/db-password"; };
      "paperless-web.env" = mkEnv {
        PAPERLESS_DBPASS = "paperless/db-password";
        PAPERLESS_SECRET_KEY = "paperless/secret-key";
        PAPERLESS_EMAIL_HOST_PASSWORD = "smtp/password";
      };
      "paperless-oidc.env".content = ''
        PAPERLESS_SOCIALACCOUNT_PROVIDERS=${mkPocketIdOidcJson "paperless/oidc-client-id" "paperless/oidc-client-secret"}
      '';
      "shelfmark.env" = mkEnv {
        EMAIL_SMTP_PASSWORD = "smtp/password";
        PROWLARR_API_KEY = "shelfmark/prowlarr-api-key";
        HARDCOVER_API_KEY = "hardcover/api-key";
        OIDC_CLIENT_ID = "shelfmark/oidc-client-id";
        OIDC_CLIENT_SECRET = "shelfmark/oidc-client-secret";
        QBITTORRENT_USERNAME = "shelfmark/rdtclient-username";
        QBITTORRENT_PASSWORD = "shelfmark/rdtclient-password";
      };
      "wealthfolio.env".content = ''
        WF_SECRET_KEY=${placeholder."wealthfolio/secret-key"}
        # WF_AUTH_PASSWORD_HASH='${placeholder."wealthfolio/password-hash"}'
        WF_OIDC_CLIENT_ID=${placeholder."wealthfolio/oidc-client-id"}
        WF_OIDC_CLIENT_SECRET=${placeholder."wealthfolio/oidc-client-secret"}
      '';
      "vikunja.env" = mkEnv {
        VIKUNJA_SERVICE_SECRET = "vikunja/service-secret";
        VIKUNJA_MAILER_PASSWORD = "smtp/password";
      };
      "floppy.env".content = ''
        SECRET=${placeholder."floppy/secret-key"}
        SOCIALACCOUNT_PROVIDERS=${mkPocketIdOidcJson "floppy/oidc-client-id" "floppy/oidc-client-secret"}
      '';
      "forgejo-db.env" = mkEnv { POSTGRES_PASSWORD = "forgejo/db-password"; };
      "forgejo-web.env" = mkEnv {
        FORGEJO__database__PASSWD = "forgejo/db-password";
        FORGEJO__security__SECRET_KEY = "forgejo/secret-key";
        FORGEJO__mailer__PASSWD = "smtp/password";
      };
      "audiomuse-ai.env" = mkEnv { POSTGRES_PASSWORD = "audiomuse-ai/db-password"; };
      "obsidian-livesync.env" = mkEnv { COUCHDB_PASSWORD = "obsidian-livesync/db-password"; };
      "home-assistant-secrets.yaml".content = ''
        home_latitude: ${placeholder."home-assistant/latitude"}
        home_longitude: ${placeholder."home-assistant/longitude"}
        home_elevation: ${placeholder."home-assistant/elevation"}
      '';
    };
  };
}
