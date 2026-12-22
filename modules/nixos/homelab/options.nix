{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkOption types;

  mkOpt = type: default: mkOption { inherit type default; };
  mkOptDesc =
    type: default: description:
    mkOption { inherit type default description; };
  mkStr = mkOpt types.str;
  mkNull = type: mkOpt (types.nullOr type) null;
  mkNullDesc = type: description: mkOptDesc (types.nullOr type) null description;
  mkNullStr = mkNull types.str;
  mkBool = mkOpt types.bool;
  mkList = type: mkOpt (types.listOf type) [ ];
  mkAttrs = type: mkOpt (types.attrsOf type) { };
  mkEnum = values: default: mkOpt (types.enum values) default;

  libraryType = types.submodule {
    options = {
      path = mkOption { type = types.str; };
      owner = mkStr "root";
      group = mkStr "root";
      mode = mkStr "0755";
    };
  };

  volumeType = types.submodule {
    options = {
      type = mkEnum [
        "bind"
        "library"
        "volume"
      ] "bind";
      source = mkNullStr;
      target = mkOption { type = types.str; };
      readOnly = mkBool false;
      library = mkNullStr;
      volume = mkNullStr;
      external = mkBool false;
      engineName = mkNullDesc types.str "Override the engine-level name for a named volume. When null, Docker derives the final name from the project and volume key. Set this only when a container expects an exact pre-known volume name.";
      owner = mkStr "root";
      group = mkStr "root";
      mode = mkStr "0755";
    };
  };

  serviceType = types.submodule {
    options = {
      enable = mkBool true;
      containerName = mkNullDesc types.str "Override the generated container name. When null, the name is derived from the app and service names. Only set this when a container requires a fixed, externally-known name (e.g. Nextcloud AIO).";
      image = mkOption { type = types.str; };
      port = mkNull types.port;
      command = mkNull (types.listOf types.str);
      entrypoint = mkNullStr;
      environment = mkAttrs types.str;
      helpers = {
        userIds =
          mkOptDesc types.bool false
            "Inject PUID and PGID derived from the host's primary user defaults.";
        timezone = mkOptDesc types.bool false "Inject TZ from config.time.timeZone.";
      };
      environmentFiles = mkList types.path;
      volumes = mkList volumeType;
      ports = mkList types.str;
      networks = mkList types.str;
      healthcheck = {
        test = mkNull (types.listOf types.str);
        interval = mkNullStr;
        timeout = mkNullStr;
        retries = mkNull types.int;
        startPeriod = mkNullStr;
      };
      dependsOn = mkAttrs (
        types.submodule {
          options.condition = mkEnum [
            "service_started"
            "service_healthy"
            "service_completed_successfully"
          ] "service_started";
        }
      );
      restart = mkEnum [
        "no"
        "on-failure"
        "always"
        "unless-stopped"
      ] "unless-stopped";
      runtime.user = mkNullStr;
      privileges = {
        networkMode = mkNullStr;
        privileged = mkBool false;
        devices = mkList types.str;
        capabilities = {
          add = mkList types.str;
          drop = mkList types.str;
        };
      };
      labels = mkAttrs types.str;
      extraServiceConfig =
        mkOptDesc (types.attrsOf types.anything) { }
          "Raw attrs merged last into the Compose service definition. Use as an escape hatch for compose options not covered by the typed API (e.g. security_opt). Values here override typed options.";
    };
  };

  appType = types.submodule {
    options = {
      enable = mkBool true;
      expose = {
        mode = mkEnum [
          "none"
          "private"
          "public"
        ] "none";
        host = mkNull types.nonEmptyStr;
        targetService = mkNullDesc types.str "Which service receives incoming traffic for this app. When null and the app has exactly one enabled service, that service is used automatically.";
        targetUpstream = mkNullDesc types.nonEmptyStr "Raw \"host:port\" Caddy reverse-proxies to verbatim, bypassing targetService and its port. Escape hatch for reaching containers this app doesn't itself declare as a service (e.g. sidecars spawned dynamically by another container). Takes precedence over targetService when set.";
        protocol =
          mkOptDesc
            (types.enum [
              "http"
              "https"
            ])
            "http"
            "Protocol Caddy uses when proxying to this service's container. Use \"https\" only when the container itself speaks TLS; \"http\" covers nearly all homelab services.";
        caddyDirectives =
          mkOptDesc types.lines ""
            "Extra Caddy directives inserted into this app's generated proxy block before reverse_proxy. Use this for small per-app ingress tweaks without replacing the whole generated host handling.";
      };
      services = mkAttrs serviceType;
    };
  };
in
{
  options.homelab = {
    enable = mkEnableOption "homelab service abstraction";
    domain =
      mkOptDesc types.str ""
        "Base domain used to expand short host labels. Must be non-empty when the homelab module is enabled.";
    lanAddress =
      mkOptDesc types.str ""
        "Host LAN IP used for local DNS and ingress. Must be non-empty when the homelab module is enabled.";
    dataDir = mkStr "/var/lib/homelab";
    ingressNetwork =
      mkOptDesc types.str "edge"
        "Name of the shared external Docker network used for ingress traffic between Caddy and exposed app backends.";

    cloudflared = {
      enable = mkBool true;
      tunnelId = mkNullStr;
    };

    caddy = {
      enable = mkBool true;
      image = mkStr "caddy:latest";
      ports = mkOpt (types.listOf types.str) [
        "80:80"
        "443:443"
        "443:443/udp"
      ];
      tunnelPort = mkOpt types.port 8080;
      openFirewall = mkBool true;
      environment = mkAttrs types.str;
      environmentFiles = mkList types.path;
      globalConfig = mkOpt types.lines "";
      extraHosts =
        mkOptDesc types.lines ""
          "Extra hand-written Caddy host handling that should live alongside the generated app hosts.";
      publicExtraHosts =
        mkOptDesc types.lines ""
          "Like extraHosts, but also rendered in the HTTP block the Cloudflare Tunnel forwards to, so the hosts are reachable from outside the LAN. Use only for hosts meant to be public.";
      extraVolumes = mkList types.str;
    };

    smtp = {
      host = mkNullDesc types.str "SMTP host shared by homelab apps. Keep passwords in app-specific environmentFiles.";
      port = mkNullDesc types.port "SMTP port shared by homelab apps.";
      security = mkOptDesc (types.enum [
        "starttls"
        "force_tls"
        "off"
      ]) "starttls" "SMTP transport mode shared by homelab apps.";
      from = mkNullDesc types.str "Default sender address for homelab apps that send mail.";
      username = mkNullDesc types.str "SMTP username shared by homelab apps. Keep passwords in app-specific environmentFiles.";
    };

    libraries = mkAttrs libraryType;
    apps = mkAttrs appType;
  };
}
