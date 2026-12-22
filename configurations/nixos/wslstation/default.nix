# ╭──────────────────────────────────────────────────────────╮
# │ NixOS WSL Configuration                                  │
# ╰──────────────────────────────────────────────────────────╯
{
  flake,
  config,
  pkgs,
  lib,
  ...
}:
let
  inherit (flake) inputs;
  inherit (inputs) self;
  inherit (config) meta;
in
{
  imports = [
    inputs.nixos-wsl.nixosModules.default

    self.nixosModules.base
    self.nixosModules.interactive-only
    self.nixosModules.loom
  ];
  wsl = {
    enable = true;
    defaultUser = meta.username;
    docker-desktop.enable = true;
    ssh-agent.enable = true;
    startMenuLaunchers = true;
    useWindowsDriver = true;
    wslConf = {
      network.hostname = "wslstation";
      interop.appendWindowsPath = false;
    };
  };

  # Packages
  environment.systemPackages =
    lib.mapAttrsToList
      (
        name: target:
        pkgs.writeShellScriptBin name ''
          exec ${target} "$@"
        ''
      )
      {
        "clip.exe" = "/mnt/c/Windows/System32/clip.exe";
        "powershell.exe" = "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe";
        "explorer.exe" = "/mnt/c/Windows/explorer.exe";
      }
    ++ [
      pkgs.glab
      self.packages.${pkgs.stdenv.hostPlatform.system}.twg
    ];

  systemd.tmpfiles.rules = [
    "d /usr/bin 0755 root root - -"
    "L+ /usr/bin/bash - - - - ${lib.getExe pkgs.bashInteractive}"
  ];

  # ── Home Manager ──────────────────────────────────────────────────────
  home-manager.users.${meta.username} = {
    imports = [
      (self + /configurations/home/wsl.nix)
    ];
  };

  # Configuration
  nixpkgs.hostPlatform = "x86_64-linux";
}
