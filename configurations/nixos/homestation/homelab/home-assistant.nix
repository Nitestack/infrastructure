{
  config,
  pkgs,
  ...
}:
let
  cfg = config.homelab;
  inherit (cfg.lib) appUrl;

  port = 8123;
  configDir = "${cfg.dataDir}/home-assistant/config";

  initialHttpStorage = pkgs.writeText "home-assistant-http-storage.json" (
    builtins.toJSON {
      version = 3;
      minor_version = 1;
      key = "http";
      data = {
        stable = {
          server_port = port;
          use_x_forwarded_for = true;
          trusted_proxies = [
            "172.16.0.0/12"
            "127.0.0.1/32"
            "::1/128"
          ];
          ip_ban_enabled = true;
          login_attempts_threshold = 5;
          cors_allowed_origins = [ "https://cast.home-assistant.io" ];
          ssl_profile = "intermediate_v6";
          use_x_frame_options = true;
          created_at = "2026-01-01T00:00:00+00:00";
          error = null;
          error_message = null;
        };
        pending = null;
        yaml_migration_done = true;
      };
    }
  );

  configurationYaml = pkgs.writeText "home-assistant-configuration.yaml" ''
    homeassistant:
      name: Home
      latitude: !secret home_latitude
      longitude: !secret home_longitude
      elevation: !secret home_elevation
      unit_system: metric
      currency: EUR
      country: DE
      time_zone: ${config.time.timeZone}
      external_url: "${appUrl cfg.apps.home-assistant}"
      internal_url: "${appUrl cfg.apps.home-assistant}"

    # Loads default set of integrations. Do not remove.
    default_config:

    frontend:
      themes: !include_dir_merge_named themes

    recorder:
      purge_keep_days: 30

    logger:
      default: warning

    # Hybrid setup: UI editors write to these files.
    automation: !include automations.yaml
    script: !include scripts.yaml
    scene: !include scenes.yaml
  '';
in
{
  homelab.apps.home-assistant = {
    expose = {
      mode = "public";
      host = "home";
    };

    services.app = {
      enable = true;
      image = "ghcr.io/home-assistant/home-assistant:2026.11.3@sha256:24e541ddae5818bf8eb27898b9ba00d0c344a655aa5097e9e9bd4b19356be847";
      inherit port;
      helpers.timezone = true;
      privileges.networkMode = "host";

      volumes = [
        {
          type = "bind";
          source = "config";
          target = "/config";
        }
        {
          type = "bind";
          source = "${configurationYaml}";
          target = "/config/configuration.yaml";
          readOnly = true;
        }
        {
          type = "bind";
          source = config.sops.templates."home-assistant-secrets.yaml".path;
          target = "/config/secrets.yaml";
          readOnly = true;
        }
      ];

      healthcheck = {
        test = [
          "CMD"
          "curl"
          "-fsS"
          "http://127.0.0.1:${toString port}/manifest.json"
        ];
        interval = "60s";
        timeout = "10s";
        retries = 3;
        startPeriod = "60s";
      };

      # Home Assistant uses s6-overlay as PID 1; do not set init = true.
      extraServiceConfig = {
        stop_grace_period = "30s";
      };
    };
  };

  systemd.tmpfiles.rules = [
    "d ${configDir}/.storage 0755 root root -"
    "C ${configDir}/.storage/http 0600 root root - ${initialHttpStorage}"
    "d ${configDir}/themes 0755 root root -"
    "f ${configDir}/automations.yaml 0644 root root - []\\n"
    "f ${configDir}/scripts.yaml 0644 root root - {}\\n"
    "f ${configDir}/scenes.yaml 0644 root root - []\\n"
  ];

  # Permit Caddy on Docker bridges to reach host-networked Home Assistant.
  # Do not expose port 8123 directly to the LAN.
  networking.firewall.extraInputRules = ''
    iifname "br-*" tcp dport ${toString port} accept
  '';
}
