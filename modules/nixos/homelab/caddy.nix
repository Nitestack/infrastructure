{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    concatStringsSep
    filter
    mkIf
    ;

  cfg = config.homelab;
  internal = cfg._internal;
  networkUnitName = "container-edge-network";
  tunnelPort = cfg.caddy.tunnelPort;

  exposedAppNames = filter (
    appName:
    internal.enabledApps.${appName}.expose.mode != "none"
    && internal.effectiveHost appName != null
    && internal.effectiveExposeService appName != null
  ) (builtins.attrNames internal.enabledApps);

  # Eligible for the shared *.${cfg.domain} wildcard block: hosts that are
  # exactly one label under cfg.domain. A Let's Encrypt wildcard cert never
  # covers the bare apex (expose.host = "@") or a fully custom foreign host
  # (expose.host containing a dot), so those keep their own top-level block.
  isWildcardHost =
    host:
    host != null
    && host != cfg.domain
    && lib.hasSuffix ".${cfg.domain}" host
    && lib.length (lib.splitString "." host) == lib.length (lib.splitString "." cfg.domain) + 1;

  wildcardAppNames = filter (
    appName: isWildcardHost (internal.effectiveHost appName)
  ) exposedAppNames;
  otherAppNames = filter (appName: !isWildcardHost (internal.effectiveHost appName)) exposedAppNames;

  isPrivateApp = appName: internal.enabledApps.${appName}.expose.mode == "private";

  indentLines =
    prefix: text:
    concatStringsSep "\n" (
      map (line: prefix + line) (builtins.filter (line: line != "") (lib.splitString "\n" text))
    );

  mkReverseProxy =
    appName:
    let
      app = internal.enabledApps.${appName};
      target =
        if app.expose.targetUpstream != null then
          app.expose.targetUpstream
        else
          let
            enabledServices = internal.enabledServicesForApp appName;
            upstreamService = internal.effectiveExposeService appName;
            service = enabledServices.${upstreamService};
            upstreamHost =
              if service.privileges.networkMode == "host" then
                cfg.lanAddress
              else
                internal.serviceContainerName appName enabledServices upstreamService;
          in
          "${upstreamHost}:${toString service.port}";
      upstream = if app.expose.protocol == "https" then "https://${target}" else target;
    in
    "reverse_proxy ${upstream}";

  appBody =
    appName:
    let
      app = internal.enabledApps.${appName};
    in
    concatStringsSep "\n" (
      lib.optional (app.expose.caddyDirectives != "") app.expose.caddyDirectives
      ++ [ (mkReverseProxy appName) ]
    );

  mkEntryPointAddress =
    scheme: host:
    if scheme == "http" then "http://${host}:${toString tunnelPort}" else "https://${host}";

  mkVirtualHost =
    scheme: appName:
    let
      body = if scheme == "http" && isPrivateApp appName then "  error 403" else appBody appName;
    in
    ''
      ${mkEntryPointAddress scheme (internal.effectiveHost appName)} {
      ${body}
      }
    '';

  mkAppHandle =
    scheme: appName:
    let
      matcherName = cfg.lib.normalizeName appName;
      body =
        if scheme == "http" && isPrivateApp appName then
          ''
            handle {
              error 403
            }
          ''
        else
          appBody appName;
    in
    ''
      @${matcherName} host ${internal.effectiveHost appName}
      handle @${matcherName} {
      ${body}
      }
    '';

  mkWildcardBlock =
    scheme:
    let
      # `extraHosts` is LAN-only (https entry point). `publicExtraHosts` also
      # goes into the http block that the Cloudflare Tunnel forwards to.
      includeExtraHosts = scheme == "https" && cfg.caddy.extraHosts != "";
      includePublicExtraHosts = cfg.caddy.publicExtraHosts != "";
      body = concatStringsSep "\n" (
        map (appName: indentLines "  " (mkAppHandle scheme appName)) wildcardAppNames
        ++ lib.optional includeExtraHosts (indentLines "  " cfg.caddy.extraHosts)
        ++ lib.optional includePublicExtraHosts (indentLines "  " cfg.caddy.publicExtraHosts)
        ++ [
          (
            if scheme == "http" then
              ''
                handle {
                  error 403
                }
              ''
            else
              ''
                handle {
                  abort
                }
              ''
          )
        ]
      );
    in
    if wildcardAppNames != [ ] || includeExtraHosts || includePublicExtraHosts then
      ''
        ${mkEntryPointAddress scheme "*.${cfg.domain}"} {
        ${body}
        }
      ''
    else
      "";

  caddyfile = pkgs.writeText "homelab-Caddyfile" ''
    ${cfg.caddy.globalConfig}
    ${mkWildcardBlock "https"}
    ${concatStringsSep "\n" (map (mkVirtualHost "https") otherAppNames)}
    ${mkWildcardBlock "http"}
    ${concatStringsSep "\n" (map (mkVirtualHost "http") otherAppNames)}
  '';

  parsePort =
    portStr:
    let
      protoParts = lib.splitString "/" portStr;
      proto = if lib.length protoParts > 1 then lib.last protoParts else "tcp";
      segments = lib.splitString ":" (lib.head protoParts);
      hasHostAddress = lib.length segments >= 3;
      hostAddress = if hasHostAddress then lib.elemAt segments (lib.length segments - 3) else null;
      hostPort =
        if lib.length segments >= 2 then
          lib.toInt (lib.elemAt segments (lib.length segments - 2))
        else
          lib.toInt (lib.head segments);
    in
    {
      inherit proto hostPort hostAddress;
    };

  loopbackTunnelPortMapping = "127.0.0.1:${toString tunnelPort}:${toString tunnelPort}";
  containerPorts = lib.unique ([ loopbackTunnelPortMapping ] ++ cfg.caddy.ports);
  parsedPorts = map parsePort containerPorts;
  externallyBoundPorts = lib.filter (
    e:
    e.hostAddress == null
    || !(builtins.elem e.hostAddress [
      "127.0.0.1"
      "::1"
    ])
  ) parsedPorts;
  firewallTCPPorts = lib.unique (
    map (e: e.hostPort) (lib.filter (e: e.proto == "tcp") externallyBoundPorts)
  );
  firewallUDPPorts = lib.unique (
    map (e: e.hostPort) (lib.filter (e: e.proto == "udp") externallyBoundPorts)
  );
in
{
  config = mkIf (cfg.enable && cfg.caddy.enable) {
    homelab.caddy = {
      # pre-built Caddy image with the caddy-dns/cloudflare plugin, so
      # automatic HTTPS works via DNS-01 for hostnames that are only
      # privately resolvable (LAN/Tailnet), not just publicly reachable ones
      image = lib.mkDefault "caddybuilds/caddy-cloudflare:2.11.9@sha256:17505a5e55432764957953787b065f400a1f1a0c280c3b4da2c99ce4746708d6";
      globalConfig = lib.mkDefault ''
        {
          acme_dns cloudflare {env.CLOUDFLARE_API_TOKEN}
          servers :${toString tunnelPort} {
            trusted_proxies static private_ranges
          }
        }
      '';
      environmentFiles = lib.mkDefault (
        lib.optional (
          config ? sops && config.sops.templates ? "caddy.env"
        ) config.sops.templates."caddy.env".path
      );
    };

    systemd.services.${config.virtualisation.oci-containers.containers."caddy".serviceName} = {
      requires = [ "${networkUnitName}.service" ];
      after = [ "${networkUnitName}.service" ];
    };

    networking.firewall = mkIf cfg.caddy.openFirewall {
      allowedTCPPorts = firewallTCPPorts;
      allowedUDPPorts = firewallUDPPorts;
    };

    virtualisation.oci-containers.containers."caddy" = {
      image = cfg.caddy.image;
      ports = containerPorts;
      environment = cfg.caddy.environment;
      environmentFiles = cfg.caddy.environmentFiles;
      volumes = [
        "${caddyfile}:/etc/caddy/Caddyfile:ro"
        "${cfg.dataDir}/caddy/data:/data"
        "${cfg.dataDir}/caddy/config:/config"
      ]
      ++ cfg.caddy.extraVolumes;
      networks = [ cfg.ingressNetwork ];
    };
  };
}
