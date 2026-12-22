{
  cfg,
  config,
  lib,
}:
let
  normalizeName = name: lib.replaceStrings [ "_" ] [ "-" ] name;

  serviceContainerName =
    appName: services: serviceName:
    let
      service = services.${serviceName};
    in
    if service.containerName != null then
      service.containerName
    else if builtins.length (builtins.attrNames services) == 1 then
      normalizeName appName
    else
      "${normalizeName appName}-${normalizeName serviceName}";

  isRelativeBindSource =
    volume: volume.type == "bind" && volume.source != null && !lib.hasPrefix "/" volume.source;

  effectiveHost =
    app:
    if app.expose.host == "@" then
      cfg.domain
    else if app.expose.host == null then
      null
    else if lib.hasInfix "." app.expose.host then
      app.expose.host
    else
      "${app.expose.host}.${cfg.domain}";

  userUid =
    let
      uid = config.users.users.${config.meta.username}.uid;
    in
    if uid != null then toString uid else "1000";
  userGid = toString config.ids.gids.users;
in
{
  inherit
    normalizeName
    serviceContainerName
    isRelativeBindSource
    effectiveHost
    userUid
    userGid
    ;

  appProjectName = normalizeName;

  resolveBindSource =
    appName: source:
    if source == null then
      throw "bind volume for app '${appName}' has null source (validation should have caught this)"
    else if lib.hasPrefix "/" source then
      source
    else
      "${cfg.dataDir}/${appName}/${source}";

  smtpEnv =
    {
      hostVar ? null,
      portVar ? null,
      fromVar ? null,
      usernameVar ? null,
      securityVar ? null,
    }:
    builtins.listToAttrs (
      lib.filter (e: e.name != null) [
        {
          name = hostVar;
          value = cfg.smtp.host;
        }
        {
          name = portVar;
          value = toString cfg.smtp.port;
        }
        {
          name = fromVar;
          value = cfg.smtp.from;
        }
        {
          name = usernameVar;
          value = cfg.smtp.username;
        }
        {
          name = securityVar;
          value = cfg.smtp.security;
        }
      ]
    );

  smtpSecurityMapped =
    {
      starttls,
      forceTls,
      off,
    }:
    {
      inherit starttls off;
      force_tls = forceTls;
    }
    .${cfg.smtp.security};

  serviceUrl =
    appName: serviceName:
    let
      services = cfg.apps.${appName}.services;
    in
    "http://${serviceContainerName appName services serviceName}:${
      toString services.${serviceName}.port
    }";

  appUrl = app: "https://${effectiveHost app}";

  renderTemplate =
    file: replacements:
    lib.replaceStrings (builtins.attrNames replacements) (builtins.attrValues replacements) (
      builtins.readFile file
    );

  mkProxyHost = name: host: upstream: extra: ''
    @${name} host ${host}
    handle @${name} {
      reverse_proxy ${upstream}${
        lib.optionalString (extra != "") (
          " {\n"
          + lib.concatStringsSep "\n" (
            map (line: "    " + line) (lib.filter (line: line != "") (lib.splitString "\n" extra))
          )
          + "\n  }"
        )
      }
    }
  '';

  allowDockerBridgePort = port: ''
    iifname "br-*" tcp dport ${toString port} accept
  '';

  pgHealthcheck = user: db: {
    test = [
      "CMD"
      "pg_isready"
      "-U"
      user
      "-d"
      db
    ];
    interval = "10s";
    timeout = "5s";
    retries = 10;
    startPeriod = "20s";
  };
}
