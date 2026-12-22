{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.homelab;
  inherit (cfg.lib) appUrl;
  di = name: "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/webp/${name}.webp";

  catalog = [
    {
      name = "Audiomuse-AI";
      icon = di "audiomuse-ai";
      docs = "https://neptunehub.github.io/AudioMuse-AI";
      repo = "NeptuneHub/AudioMuse-AI";
      container = "audiomuse-ai-flask-app";
      app = "audiomuse-ai";
      desc = "Music Analysis";
      id = "audiomuse-ai";
      children = {
        audiomuse-ai-worker-instance = "Worker";
        audiomuse-postgres = "PostgreSQL";
      };
    }
    {
      name = "AdGuard Home";
      icon = "di:adguard-home";
      docs = "https://adguard-dns.io/kb";
      repo = "AdguardTeam/AdGuardHome";
      container = "adguard-home";
      url = "https://dns.${cfg.domain}";
      desc = "Network-wide Ad Blocker";
    }
    {
      name = "AdventureLog";
      icon = "di:adventure-log";
      docs = "https://adventurelog.app/docs/intro/adventurelog_overview.html";
      repo = "seanmorley15/AdventureLog";
      container = "adventurelog-frontend";
      app = "adventure-log";
      desc = "Travel Tracker";
      id = "adventurelog";
      children = {
        adventurelog-backend = "Backend";
        adventurelog-db = "PostGIS";
      };
    }
    {
      name = "beets";
      icon = di "beets";
      docs = "https://beets.readthedocs.io";
      repo = "beetbox/beets";
      container = "beets";
      desc = "Music Manager";
    }
    {
      name = "Beszel";
      icon = "di:beszel";
      docs = "https://beszel.dev/guide";
      repo = "henrygd/beszel";
      container = "beszel-hub";
      app = "beszel";
      desc = "Server Monitoring";
      id = "beszel";
      children.beszel-agent = "Agent";
    }
    {
      name = "Caddy";
      icon = "di:caddy";
      docs = "https://caddyserver.com/docs";
      repo = "caddyserver/caddy";
      container = "caddy";
      desc = "HTTPS Server";
    }
    {
      name = "BookOrbit";
      icon = "di:bookstack";
      docs = "https://bookorbit.app";
      repo = "bookorbit/bookorbit";
      container = "bookorbit-app";
      app = "bookorbit";
      desc = "E-book Library";
      id = "bookorbit";
      children.bookorbit-db = "PostgreSQL";
    }
    {
      name = "Cloudflared";
      icon = "di:cloudflare";
      docs = "https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel";
      repo = "cloudflare/cloudflared";
    }
    {
      name = "Ente Auth";
      docsTitle = "Ente";
      icon = "https://cdn.jsdelivr.net/gh/selfhst/icons/webp/ente-auth.webp";
      docs = "https://help.ente.io";
      repo = "ente-io/ente";
      container = "ente-web";
      app = "ente";
      desc = "Two-factor Authenticator";
      id = "ente";
      children = {
        ente-museum = "Museum (API Server)";
        ente-postgres = "PostgreSQL";
      };
    }
    {
      name = "FlareSolverr";
      icon = "di:flaresolverr";
      docs = "https://github.com/FlareSolverr/FlareSolverr";
      repo = "FlareSolverr/FlareSolverr";
    }
    {
      name = "FreshRSS";
      icon = "di:freshrss";
      docs = "https://freshrss.github.io/FreshRSS/en";
      repo = "FreshRSS/FreshRSS";
      container = "freshrss";
      app = "freshrss";
      desc = "Feed Aggregator";
    }
    {
      name = "Floppy";
      icon = "https://raw.githubusercontent.com/dannyvfilms/Floppy/latest/docs/brand/floppy-logo-white.png";
      docs = "https://github.com/dannyvfilms/Floppy/wiki";
      repo = "dannyvfilms/Floppy";
      container = "floppy";
      app = "floppy";
      desc = "Media Tracker";
      id = "floppy";
      children.floppy-redis = "Redis";
    }
    {
      name = "Forgejo";
      icon = "di:forgejo";
      docs = "https://forgejo.org/docs/latest/";
      repo = "codeberg:forgejo/forgejo";
      container = "forgejo-web";
      app = "forgejo";
      desc = "Git Forge";
      id = "forgejo";
      children.forgejo-db = "PostgreSQL";
    }
    {
      name = "Glance";
      icon = "di:glance";
      docs = "https://github.com/glanceapp/glance/blob/main/docs/configuration.md";
      repo = "glanceapp/glance";
      container = "glance";
      app = "glance";
      desc = "Dashboard";
    }
    {
      name = "Home Assistant";
      icon = "di:home-assistant";
      docs = "https://www.home-assistant.io/docs";
      repo = "home-assistant/core";
      container = "home-assistant";
      app = "home-assistant";
      desc = "Smart Home";
    }
    {
      name = "Immich";
      icon = "di:immich";
      docs = "https://immich.app/docs";
      repo = "immich-app/immich";
      container = "immich_server";
      app = "immich";
      desc = "Photo & Video Manager";
      id = "immich";
      children = {
        immich_machine_learning = "Machine Learning";
        immich_redis = "Valkey";
        immich_postgres = "PostgreSQL";
      };
    }
    {
      name = "IT Tools";
      icon = "di:it-tools";
      repo = "CorentinTh/it-tools";
      container = "it-tools";
      app = "it-tools";
      desc = "Developer Tools";
    }
    {
      name = "Navidrome";
      icon = "di:navidrome";
      docs = "https://navidrome.org/docs";
      repo = "navidrome/navidrome";
      container = "navidrome";
      app = "navidrome";
      desc = "Music Server";
    }
    {
      name = "NextCloud";
      docsTitle = "Nextcloud";
      icon = "di:nextcloud";
      docs = "https://github.com/nextcloud/all-in-one";
      repo = "nextcloud/all-in-one";
      container = "nextcloud-aio-nextcloud";
      app = "nextcloud";
      desc = "Cloud";
      id = "nextcloud";
      children = {
        nextcloud-aio-mastercontainer = "All-in-One";
        nextcloud-aio-apache = "Apache";
        nextcloud-aio-database = "Database";
        nextcloud-aio-notify-push = "Notify Push";
        nextcloud-aio-redis = "Redis";
        nextcloud-aio-collabora = "Collabora";
        nextcloud-aio-imaginary = "Imaginary";
        nextcloud-aio-whiteboard = "Whiteboard";
      };
    }
    {
      name = "Paperless-ngx";
      icon = "di:paperless-ngx";
      docs = "https://docs.paperless-ngx.com";
      repo = "paperless-ngx/paperless-ngx";
      container = "paperless-web";
      app = "paperless";
      desc = "Document Archive";
      id = "paperless";
      children = {
        paperless-db = "PostgreSQL";
        paperless-redis = "Valkey";
        paperless-gotenberg = "Gotenberg";
        paperless-tika = "Tika";
      };
    }
    {
      name = "Pocket ID";
      icon = "di:pocket-id";
      docs = "https://pocket-id.org/docs";
      repo = "pocket-id/pocket-id";
      container = "pocket-id";
      app = "pocket-id";
      desc = "OIDC Provider";
    }
    {
      name = "Prowlarr";
      docsTitle = "Servarr";
      docsIcon = "di:servarr";
      icon = "di:prowlarr";
      docs = "https://wiki.servarr.com";
      repo = "Prowlarr/Prowlarr";
      container = "prowlarr-web";
      app = "prowlarr";
      desc = "Indexer Manager";
      id = "prowlarr";
      children.prowlarr-flaresolverr = "FlareSolverr";
    }
    {
      name = "Real-Debrid Torrent Client";
      icon = "di:real-debrid";
      docs = "https://github.com/rogerfar/rdt-client";
      repo = "rogerfar/rdt-client";
      container = "rdtclient";
      app = "rdtclient";
      desc = "Torrent Client";
    }
    {
      name = "Shelfmark";
      icon = di "shelfmark";
      docs = "https://github.com/calibrain/shelfmark";
      repo = "calibrain/shelfmark";
      container = "shelfmark";
      app = "shelfmark";
      desc = "Book Downloader";
    }
    {
      name = "Vaultwarden";
      icon = "si:vaultwarden";
      docs = "https://github.com/dani-garcia/vaultwarden/wiki";
      repo = "dani-garcia/vaultwarden";
      container = "vaultwarden";
      app = "vaultwarden";
      desc = "Password Manager";
    }
    {
      name = "Wealthfolio";
      icon = "sh:wealthfolio";
      docs = "https://wealthfolio.app/docs/introduction";
      repo = "wealthfolio/wealthfolio";
      container = "wealthfolio";
      app = "wealthfolio";
      desc = "Investment Tracker";
    }
  ];

  docLinks = map (entry: {
    title = entry.docsTitle or entry.name;
    url = entry.docs;
    icon = entry.docsIcon or entry.icon;
  }) (lib.filter (entry: entry ? docs) catalog);

  releaseRepos = map (entry: entry.repo) (lib.filter (entry: entry ? repo) catalog);

  containers =
    lib.foldl' (
      acc: entry:
      let
        resolvedUrl = if entry ? app then appUrl cfg.apps.${entry.app} else entry.url or null;
        parentAttrs = {
          inherit (entry) name icon;
          description = entry.desc;
        }
        // lib.optionalAttrs (resolvedUrl != null) { url = resolvedUrl; }
        // lib.optionalAttrs (entry ? id) { inherit (entry) id; };
        childAttrs = lib.mapAttrs (_: name: {
          inherit name;
          parent = entry.id;
        }) (entry.children or { });
      in
      acc // { ${entry.container} = parentAttrs; } // childAttrs
    ) { } (lib.filter (entry: entry ? container) catalog)
    // {
      nextcloud-aio-borgbackup.hide = true;
      nextcloud-aio-watchtower.hide = true;
    };

  glanceConfig = (pkgs.formats.yaml { }).generate "glance.yml" {
    server.proxied = true;
    theme = {
      disable-picker = true;
      background-color = "240 21 15";
      contrast-multiplier = 1.2;
      primary-color = "217 92 83";
      positive-color = "115 54 76";
      negative-color = "347 70 65";
    };
    auth = {
      secret-key = "\${secret:glance_secret}";
      users."\${secret:glance_user}".password-hash = "\${secret:glance_password_hash}";
    };
    branding = {
      logo-text = "Dashboard";
      app-name = "Dashboard";
      hide-footer = true;
    };
    pages = [
      {
        name = "Dashboard";
        hide-desktop-navigation = true;
        columns = [
          {
            size = "small";
            widgets = [
              {
                type = "bookmarks";
                hide-header = true;
                groups = [
                  {
                    title = "Services";
                    links = [
                      {
                        title = "Cloudflare";
                        url = "https://dash.cloudflare.com";
                        icon = "di:cloudflare";
                      }
                      {
                        title = "FRITZ!Box";
                        url = "http://192.168.178.1";
                        icon = "di:fritzbox";
                      }
                      {
                        title = "Namecheap";
                        url = "https://ap.www.namecheap.com/";
                        icon = "di:namecheap";
                      }
                    ];
                  }
                  {
                    title = "Documentation";
                    links = docLinks;
                  }
                  {
                    title = "Nix";
                    links = [
                      {
                        title = "Packages";
                        url = "https://search.nixos.org/packages?channel=unstable";
                        icon = "di:nixos";
                      }
                      {
                        title = "Options";
                        url = "https://search.nixos.org/options?channel=unstable";
                        icon = "di:nixos";
                      }
                      {
                        title = "Home Manager";
                        url = "https://nix-community.github.io/home-manager/options/home-manager/index.html";
                        icon = "di:nixos";
                      }
                      {
                        title = "Wiki";
                        url = "https://wiki.nixos.org";
                        icon = "di:nixos";
                      }
                    ];
                  }
                  {
                    title = "Selfhosted";
                    links = [
                      {
                        title = "Awesome Selfhosted";
                        url = "https://awesome-selfhosted.net";
                        icon = "https://awesome-selfhosted.net/_static/logo.svg";
                      }
                      {
                        title = "Awesome Sysadmin";
                        url = "https://github.com/awesome-foss/awesome-sysadmin";
                        icon = "https://avatars.githubusercontent.com/u/20512645";
                      }
                      {
                        title = "Awesome *Arr";
                        url = "https://ravencentric.cc/awesome-arr";
                        icon = "di:github";
                      }
                      {
                        title = "selfh.st";
                        url = "https://selfh.st";
                        icon = "di:selfh-st";
                      }
                    ];
                  }
                  {
                    title = "Repositories";
                    links = [
                      {
                        title = "Infrastructure";
                        url = "https://github.com/Nitestack/infrastructure";
                        icon = "di:github";
                      }
                    ];
                  }
                ];
              }
            ];
          }
          {
            size = "full";
            widgets = [
              {
                type = "docker-containers";
                hide-header = true;
                inherit containers;
              }
              {
                type = "group";
                widgets = [
                  {
                    type = "reddit";
                    subreddit = "selfhosted";
                  }
                  {
                    type = "reddit";
                    subreddit = "sysadmin";
                  }
                  {
                    type = "reddit";
                    subreddit = "homelab";
                  }
                  { type = "hacker-news"; }
                  { type = "lobsters"; }
                ];
              }
              {
                type = "videos";
                channels = [
                  "UCZNhwA1B5YqiY1nLzmM0ZRg" # Christian Lempa
                  "UCgdTVe88YVSrOZ9qKumhULQ" # Hardware Haven
                  "UCR-DXc1voovS8nhAvccRZhg" # Jeff Geerling
                  "UC9x0AN7BWHpCDHSm9NiJFJQ" # NetworkChuck
                  "UCjSEJkpGbcZhvo0lr-44X_w" # TechHut
                  "UCOk-gHyjcWZNj3Br4oxwh0A" # Techno Tim
                  "UCsnGwSIHyoYN0kiINAGUKxg" # Wolfgang's Channel
                ];
              }
            ];
          }
          {
            size = "small";
            widgets = [
              {
                type = "releases";
                token = "\${secret:glance_github_api_token}";
                show-source-icon = true;
                collapse-after = -1;
                limit = builtins.length releaseRepos;
                repositories = releaseRepos;
              }
            ];
          }
        ];
      }
    ];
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

      volumes = [
        {
          source = "${glanceConfig}";
          target = "/app/config/glance.yml";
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
