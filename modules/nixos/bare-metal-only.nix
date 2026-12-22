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

  # Keep builds and GC from starving desktop UI, games, or homelab services.
  nix = {
    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";
  };

  # User Groups
  users.users.${meta.username}.extraGroups = [ "networkmanager" ];

  security.pam.services.sshd.showMotd = lib.mkForce false;

  # Services
  services = {
    smartd.enable = true;
    tailscale.enable = true;
  };

  zramSwap.enable = true;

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
