# ╭──────────────────────────────────────────────────────────╮
# │ NixOS Desktop Configuration                              │
# ╰──────────────────────────────────────────────────────────╯
{
  flake,
  config,
  pkgs,
  ...
}:
let
  inherit (flake.inputs) self;
  inherit (config) meta;

  dp2Width = 1920;

  # Ente Auth unlocks through the polkit action `com.ente.auth.unlock`. Nixpkgs
  # keeps the policy inside the app assets, so expose it under share/polkit-1
  # where NixOS' polkit reads installed actions.
  enteAuthPolkitPolicy = pkgs.runCommand "ente-auth-polkit-policy" { } ''
    install -Dm0644 \
      ${pkgs.ente-auth}/app/ente-auth/data/flutter_assets/assets/polkit/com.ente.auth.policy \
      $out/share/polkit-1/actions/com.ente.auth.policy
  '';
in
{
  imports = [
    ./hardware-configuration.nix

    self.nixosModules.base
    self.nixosModules.bare-metal-only
    self.nixosModules.interactive-only

    self.nixosModules.audio
    self.nixosModules.backlight
    self.nixosModules.davinci-resolve
    self.nixosModules.dux
    self.nixosModules.flatpak
    self.nixosModules.games
    self.nixosModules.gnome
    self.nixosModules.hyprland
    self.nixosModules.logiops
  ];

  # Monitors
  meta.monitors = [
    {
      name = "DP-2";
      resolution = "${toString dp2Width}x1080";
      refreshRate = 144;
      position = {
        x = 0;
        y = 0;
      };
      backlight = {
        i2cBus = "i2c-7";
        device = "ddcci7";
        busName = "AMDGPU DM aux hw bus 1"; # grep -r "AMDGPU DM aux hw bus" /sys/bus/i2c/devices/i2c-7/name
      };
    }
    {
      name = "DP-1";
      resolution = "1920x1080";
      refreshRate = 200;
      position = {
        x = dp2Width;
        y = 0;
      };
      isDefault = true;
      backlight = {
        i2cBus = "i2c-6";
        device = "ddcci6";
        busName = "AMDGPU DM aux hw bus 0"; # grep -r "AMDGPU DM aux hw bus" /sys/bus/i2c/devices/i2c-6/name
      };
    }
  ];

  # ── Home Manager ──────────────────────────────────────────────────────
  home-manager.users.${meta.username} = {
    imports = [ (self + /configurations/home/desktop.nix) ];
  };

  # OnlyOffice 9.4 still requires GTK2. Keep the exception on this host and
  # retain Nixpkgs' warning for the broken package.
  nixpkgs.config.problems.handlers."gtk+".broken = "warn";

  # ── Packages ──────────────────────────────────────────────────────────
  environment.systemPackages = with pkgs; [
    (bottles.override {
      removeWarningPopup = true;
    })
    chatgpt
    endeavour
    ente-auth
    enteAuthPolkitPolicy
    flacon
    karere
    kid3
    mpv # feishin dependency
    proton-vpn
    stremio-linux-shell
  ];

  # ── Networking ────────────────────────────────────────────────────────
  networking = {
    hostName = "nixstation";
    firewall = {
      allowedTCPPorts = [
        57621 # Spotify: sync local tracks from fs with mobile devices in the same network
      ];
      allowedUDPPorts = [ 5353 ]; # Spotify: enables discovery of Spotify Connect devices
    };
    interfaces.enp8s0.wakeOnLan.enable = true;
  };

  # Users
  users.users.${meta.username} = {
    extraGroups = [
      "audio"
      "libvirtd"
      "video"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ0+BKbfkmqQWRQ8ptCy6qKa6M4m1kEZ7Fh35Ry1I5cG homestation"
    ];
  };

  # Services
  programs = {
    gnupg.agent.pinentryPackage = pkgs.pinentry-gnome3;
    virt-manager.enable = true;
  };

  # Virtualization
  virtualisation = {
    libvirtd.enable = true;
    docker.autoPrune.flags = [
      "--all"
      "--filter=until=168h"
    ];
  };

  services = {
    # Avoid nsncd worker exhaustion causing five-second NSS stalls.
    # https://github.com/twosigma/nsncd/issues/158
    nscd.enableNsncd = false;
    tailscale = {
      useRoutingFeatures = "client";
      extraSetFlags = [ "--accept-routes" ];
    };
    xserver = {
      enable = true;
      excludePackages = [ pkgs.xterm ];
    };
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true;
  };
}
