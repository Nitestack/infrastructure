{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    attrNames
    attrValues
    escapeShellArg
    foldl'
    hasPrefix
    mapAttrs
    mapAttrs'
    mkIf
    nameValuePair
    optional
    optionalAttrs
    optionalString
    ;

  cfg = config.homelab;
  internal = cfg._internal;
  dockerCompose = lib.getExe pkgs.docker-compose;
  yamlFormat = pkgs.formats.yaml { };

  volumeToCompose =
    appName: volume:
    let
      source =
        if volume.type == "bind" then
          cfg.lib.resolveBindSource appName volume.source
        else if volume.type == "library" then
          cfg.libraries.${volume.library}.path
        else
          volume.volume;
    in
    "${source}:${volume.target}${optionalString volume.readOnly ":ro"}";

  serviceNeedsIngressNetwork =
    appName: serviceName:
    let
      enabledServices = internal.enabledServicesForApp appName;
      service = enabledServices.${serviceName};
      upstreamService = internal.effectiveExposeService appName;
    in
    service.privileges.networkMode == null
    && upstreamService == serviceName
    && internal.effectiveHost appName != null;

  healthcheckToCompose =
    hc:
    optionalAttrs (hc.test != null) (
      {
        inherit (hc) test;
      }
      // optionalAttrs (hc.interval != null) { inherit (hc) interval; }
      // optionalAttrs (hc.timeout != null) { inherit (hc) timeout; }
      // optionalAttrs (hc.retries != null) { inherit (hc) retries; }
      // optionalAttrs (hc.startPeriod != null) { start_period = hc.startPeriod; }
    );

  networksForApp =
    appName: projectName:
    let
      serviceNames = attrNames (internal.enabledServicesForApp appName);
    in
    {
      default.name = projectName;
    }
    // optionalAttrs (builtins.any (serviceNeedsIngressNetwork appName) serviceNames) {
      ${cfg.ingressNetwork}.external = true;
    };

  namedVolumesForApp =
    appName:
    foldl' (
      acc: service:
      foldl' (
        volumeAcc: volume:
        if volume.type == "volume" then
          volumeAcc
          // {
            ${volume.volume} =
              optionalAttrs volume.external { external = true; }
              // optionalAttrs (volume.engineName != null) { name = volume.engineName; };
          }
        else
          volumeAcc
      ) acc service.volumes
    ) { } (attrValues (internal.enabledServicesForApp appName));

  helperEnvironment =
    service:
    let
      isLinuxServerImage = builtins.any (prefix: hasPrefix prefix service.image) [
        "docker.io/linuxserver/"
        "ghcr.io/linuxserver/"
        "linuxserver/"
        "lscr.io/linuxserver/"
      ];
    in
    optionalAttrs (isLinuxServerImage || service.helpers.userIds) {
      PUID = cfg.lib.userUid;
      PGID = cfg.lib.userGid;
    }
    // optionalAttrs (isLinuxServerImage || service.helpers.timezone) {
      TZ = config.time.timeZone;
    };

  serviceToCompose =
    appName: serviceName: service:
    let
      enabledServices = internal.enabledServicesForApp appName;
      environment = helperEnvironment service // service.environment;
      healthcheck = healthcheckToCompose service.healthcheck;
      networks =
        optional (service.privileges.networkMode == null) "default"
        ++ optional (serviceNeedsIngressNetwork appName serviceName) cfg.ingressNetwork
        ++ lib.optionals (service.privileges.networkMode == null) service.networks;
    in
    {
      inherit (service) image restart;
      container_name = internal.serviceContainerName appName enabledServices serviceName;
      logging.driver = "journald";
    }
    // optionalAttrs (service.volumes != [ ]) {
      volumes = map (volumeToCompose appName) service.volumes;
    }
    // optionalAttrs (service.dependsOn != { }) {
      depends_on = mapAttrs (_: dep: { inherit (dep) condition; }) service.dependsOn;
    }
    // optionalAttrs (healthcheck != { }) { inherit healthcheck; }
    // optionalAttrs (service.privileges.capabilities.add != [ ]) {
      cap_add = service.privileges.capabilities.add;
    }
    // optionalAttrs (service.privileges.capabilities.drop != [ ]) {
      cap_drop = service.privileges.capabilities.drop;
    }
    // optionalAttrs (environment != { }) { inherit environment; }
    // optionalAttrs (service.labels != { }) { inherit (service) labels; }
    // optionalAttrs (service.environmentFiles != [ ]) {
      env_file = map toString service.environmentFiles;
    }
    // optionalAttrs (service.command != null) { inherit (service) command; }
    // optionalAttrs (service.entrypoint != null) { inherit (service) entrypoint; }
    // optionalAttrs (service.ports != [ ]) { inherit (service) ports; }
    // optionalAttrs (service.port != null && service.privileges.networkMode != "host") {
      expose = [ (toString service.port) ];
    }
    // optionalAttrs (service.runtime.user != null) { user = service.runtime.user; }
    // optionalAttrs (service.privileges.networkMode != null) {
      network_mode = service.privileges.networkMode;
    }
    // optionalAttrs service.privileges.privileged { privileged = true; }
    // optionalAttrs (service.privileges.devices != [ ]) { inherit (service.privileges) devices; }
    // optionalAttrs (networks != [ ]) { inherit networks; }
    // service.extraServiceConfig;

  composeProjects = mapAttrs' (
    appName: _:
    let
      projectName = internal.appProjectName appName;
      namedVolumes = namedVolumesForApp appName;
      composeAttrs = {
        services = mapAttrs (serviceToCompose appName) (internal.enabledServicesForApp appName);
        networks = networksForApp appName projectName;
      }
      // optionalAttrs (namedVolumes != { }) { volumes = namedVolumes; };
      composeFile = yamlFormat.generate "homelab-${projectName}-compose.yaml" composeAttrs;
    in
    nameValuePair projectName {
      inherit composeAttrs composeFile;
      serviceName = "homelab-${projectName}";
    }
  ) internal.enabledApps;
in
{
  options.homelab._composeProjects = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    readOnly = true;
    internal = true;
  };

  config = lib.mkMerge [
    { homelab._composeProjects = if cfg.enable then composeProjects else { }; }
    (mkIf cfg.enable {
      systemd.services = mapAttrs' (
        projectName: project:
        nameValuePair project.serviceName {
          description = "Homelab Compose stack for ${projectName}";
          wantedBy = [ "multi-user.target" ];
          after = [
            "docker.service"
            "docker.socket"
            "container-edge-network.service"
          ];
          requires = [
            "docker.service"
            "docker.socket"
            "container-edge-network.service"
          ];
          path = [ pkgs.docker ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${dockerCompose} --project-name ${escapeShellArg projectName} --file ${project.composeFile} up --detach --remove-orphans";
            ExecStop = "${dockerCompose} --project-name ${escapeShellArg projectName} --file ${project.composeFile} stop";
          };
        }
      ) composeProjects;
    })
  ];
}
