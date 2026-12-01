# ╭──────────────────────────────────────────────────────────╮
# │ NixOS Base Configuration                                 │
# ╰──────────────────────────────────────────────────────────╯
{
  config,
  pkgs,
  ...
}:
let
  inherit (config) meta;
in
{
  imports = [
    ../shared/system/base.nix
    ./sops.nix
  ];

  # Nix
  documentation.nixos.enable = false;

  # ── Users ─────────────────────────────────────────────────────────────
  users = {
    users.${meta.username} = {
      isNormalUser = true;
      extraGroups = [
        "docker"
        "wheel"
      ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ0+BKbfkmqQWRQ8ptCy6qKa6M4m1kEZ7Fh35Ry1I5cG homestation"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAE51+iQSvnNjWATieu+alWv351eNsQmF7jRXUvty/ZH nixstation"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINqfwTlUnVgk7oLwIy5b9wFn1yShMOYU7eYXqnpK4VD0 wslstation"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO7L6GoOmhnNLml0F4i6kFFNSyWZ3uF1LeJ+MpDk22JT phonestation"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO6egS4kyK6TIE4+3nZUonv3BtDR9tnyCzMn9RO5Q3fJ winstation"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILXfvlV4sodQ/69iAmNiHBqv6ge6yTSjIhmvgedqQjoH ipadstation"
      ];
    };
    defaultUserShell = pkgs.zsh;
  };

  # ── Programs ──────────────────────────────────────────────────────────
  programs = {
    git = {
      enable = true;
      prompt.enable = true;
    };
    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };
    nh = {
      enable = true;
      clean.enable = true;
    };
    nix-ld.enable = true;
  };

  # ── Services ──────────────────────────────────────────────────────────
  services = {
    avahi = {
      enable = true;
      nssmdns4 = true; # Enable mDNS for IPv4
      nssmdns6 = true; # Enable mDNS for IPv6
      openFirewall = true; # Open the firewall for Avahi
      settings.server = {
        use-ipv4 = true; # Ensure IPv4 support
        use-ipv6 = true; # Ensure IPv6 support
      };
    };
    fstrim.enable = true;
    openssh = {
      enable = true;
      settings = {
        PrintLastLog = false;
        # Opinionated: forbid root login through SSH.
        PermitRootLogin = "no";
        # Opinionated: use keys only.
        # Remove if you want to SSH using passwords
        PasswordAuthentication = false;
      };
    };
  };

  # ── Localization ──────────────────────────────────────────────────────
  i18n =
    let
      english = "en_US.UTF-8";
      german = "de_DE.UTF-8";
    in
    {
      defaultLocale = english;
      extraLocaleSettings = {
        LC_ADDRESS = german;
        LC_IDENTIFICATION = german;
        LC_MEASUREMENT = german;
        LC_MONETARY = german;
        LC_NAME = german;
        LC_NUMERIC = german;
        LC_PAPER = german;
        LC_TELEPHONE = german;
        LC_TIME = german;
      };
    };

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "24.05";
}
