# ╭──────────────────────────────────────────────────────────╮
# │ Bare Metal Only Configuration                            │
# ╰──────────────────────────────────────────────────────────╯
{
  config,
  flake,
  lib,
  ...
}:
let
  inherit (flake.inputs) self;
  inherit (config) meta;
in
{
  imports = [
    self.nixosModules.boot
  ];

  # User Groups
  users.users.${meta.username}.extraGroups = [ "networkmanager" ];

  security.pam.services.sshd.showMotd = lib.mkForce false;

  # Services
  services.tailscale.enable = true;

  # Virtualization
  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  # Networking
  networking = {
    networkmanager.enable = true;
    nftables.enable = true;
  };
}
