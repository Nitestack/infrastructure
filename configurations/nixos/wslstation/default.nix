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

    ./loom.nix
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

  programs.gnupg.agent.pinentryPackage = pkgs.pinentry-gnome3;

  # Packages
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "clip.exe" ''
      exec /mnt/c/Windows/System32/clip.exe "$@"
    '')
    (pkgs.writeShellScriptBin "powershell.exe" ''
      exec /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe "$@"
    '')
    (pkgs.writeShellScriptBin "explorer.exe" ''
      exec /mnt/c/Windows/explorer.exe "$@"
    '')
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
