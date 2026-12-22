{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.homelab;
  generatedUnitNames = map (p: p.serviceName) (lib.attrValues cfg._composeProjects);
in
{
  config = lib.mkIf (cfg.enable && generatedUnitNames != [ ]) {
    systemd.services.container-edge-network = {
      description = "Create homelab Docker networks";
      wantedBy = [ "multi-user.target" ];
      after = [
        "docker.service"
        "docker.socket"
      ];
      requires = [
        "docker.service"
        "docker.socket"
      ];
      before = map (name: "${name}.service") generatedUnitNames;
      path = [ pkgs.docker ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        if ! docker network inspect ${lib.escapeShellArg cfg.ingressNetwork} >/dev/null 2>&1; then
          docker network create ${lib.escapeShellArg cfg.ingressNetwork} >/dev/null || \
            docker network inspect ${lib.escapeShellArg cfg.ingressNetwork} >/dev/null
        fi
      '';
    };
  };
}
