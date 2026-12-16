# ╭──────────────────────────────────────────────────────────╮
# │ Loom                                                     │
# ╰──────────────────────────────────────────────────────────╯
# Shared wiring of Loom's NixOS module (services.loom, from Nitestack/loom). The roles of each
# host live in configurations/nixos/<host>/loom.nix.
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

  # Nitestack/loom is private: Nix reads it with a read-only fine-grained token (Contents: read on that repo only).
  # The secret holds one nix.conf line, `access-tokens = github.com=<token>`; `!include` skips a missing file, so the
  # first switch on a host passes the token once by hand (docs/loom.md).
  sops.secrets."nix-access-tokens" = {
    sopsFile = inputs.self + /secrets/shared/nix.yaml;
    key = "access-tokens";
    owner = meta.username;
    mode = "0400";
  };
  nix.extraOptions = ''
    !include ${config.sops.secrets."nix-access-tokens".path}
  '';

  # The owner account of Loom's units on every host (lingering is enabled for it).
  services.loom.user = meta.username;
}
