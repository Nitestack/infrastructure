# ╭──────────────────────────────────────────────────────────╮
# │ Loom                                                     │
# ╰──────────────────────────────────────────────────────────╯
{
  config,
  flake,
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
    mode = "0400";
  };
  nix.extraOptions = ''
    !include ${config.sops.secrets."nix-access-tokens".path}
  '';

  services.loom.user = meta.username;
}
