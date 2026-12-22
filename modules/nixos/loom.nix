# ╭──────────────────────────────────────────────────────────╮
# │ Loom                                                     │
# ╰──────────────────────────────────────────────────────────╯
{
  config,
  flake,
  lib,
  pkgs,
  ...
}:
let
  inherit (flake) inputs;
  inherit (config) meta;
in
{
  imports = [ inputs.loom.nixosModules.default ];

  sops.secrets."nix-access-tokens" = {
    sopsFile = inputs.self + /secrets/shared/nix.yaml;
    key = "access-tokens";
    owner = meta.username;
  };
  nix.extraOptions = ''
    !include ${config.sops.secrets."nix-access-tokens".path}
  '';

  services.loom = {
    user = meta.username;
    join = lib.mkIf (!config.services.loom.control.enable) {
      enable = true;
      control = "https://192.168.178.20:7415";
      pin = "sha256:b92a61cf37c698df2e14903e3e98d9410be57541e915b46ecaf82713d496169a";
      worktreeRoot = "/home/${meta.username}/loom-runs";
      runPort = 38270;
      devenv = pkgs.devenv;
    };
  };
}
