# ╭──────────────────────────────────────────────────────────╮
# │ NixOS Base Configuration                                 │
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
  inherit (inputs) self;
  inherit (config) meta;

  nix-flake-update = pkgs.writeShellApplication {
    name = "nix-flake-update";
    text = ''nix flake update --commit-lock-file --flake ~/infrastructure "$@"'';
  };
in
{
  imports = [
    ./sops.nix
  ];

  options.meta = lib.mkOption {
    type = lib.types.submodule {
      freeformType = lib.types.attrsOf lib.types.anything;
      options = {
        monitors = lib.mkOption {
          default = [ ];
          type = lib.types.listOf (
            lib.types.submodule {
              options = {
                name = lib.mkOption { type = lib.types.str; };
                resolution = lib.mkOption { type = lib.types.str; };
                refreshRate = lib.mkOption { type = lib.types.int; };
                position = lib.mkOption {
                  type = lib.types.submodule {
                    options = {
                      x = lib.mkOption { type = lib.types.int; };
                      y = lib.mkOption {
                        type = lib.types.int;
                        default = 0;
                      };
                    };
                  };
                };
                scale = lib.mkOption {
                  type = lib.types.float;
                  default = 1.0;
                };
                isDefault = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                };
                backlight = lib.mkOption {
                  type = lib.types.nullOr (
                    lib.types.submodule {
                      options = {
                        i2cBus = lib.mkOption { type = lib.types.str; };
                        busName = lib.mkOption { type = lib.types.str; };
                        device = lib.mkOption { type = lib.types.str; };
                      };
                    }
                  );
                  default = null;
                };
              };
            }
          );
        };
        maxRefreshRate = lib.mkOption {
          type = lib.types.int;
          default = lib.foldl' (max: m: lib.max max m.refreshRate) 0 config.meta.monitors;
          readOnly = true;
        };
      };
    };
  };

  config = {
    meta = import ../../meta.nix {
      inherit pkgs inputs;
    };

    nixpkgs = {
      config.allowUnfree = true;
      overlays = lib.attrValues self.overlays;
    };

    nix =
      let
        flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
      in
      {
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          flake-registry = "";
          nix-path = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
          trusted-users = [
            "root"
            "@wheel"
          ];
          substituters = [
            "https://cache.numtide.com"
            "https://aix.cachix.org"
          ];
          trusted-public-keys = [
            "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
            "aix.cachix.org-1:c0IW+eWOy52koB+dxrz2g7hGHOqwgjZya9G5kXql7uc="
          ];
          auto-optimise-store = true;
        };
        channel.enable = false;
        registry = lib.mapAttrs (_: flake: { inherit flake; }) flakeInputs;
      };

    documentation.nixos.enable = false;

    environment = {
      systemPackages = with pkgs; [
        curl
        wget

        bind
        duf
        k9s
        kubectl
        kubeshark
        ncdu
        nmap
        nushell
        openssl
        sops
        unzip
        yq
        zip

        nix-flake-update
        nix-prefetch-git
        nixfmt
      ];
      shells = [
        "/run/current-system/sw/bin/nu"
        (lib.getExe pkgs.nushell)
      ];
    };

    home-manager = {
      backupFileExtension = "backup";
      extraSpecialArgs = {
        inherit meta;
      };
    };

    # ── Users ─────────────────────────────────────────────────────────────
    users = {
      users.${meta.username} = {
        inherit (meta) description;
        isNormalUser = true;
        linger = true;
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
      gnupg.agent = {
        enable = true;
        settings = {
          default-cache-ttl = 86400;
          max-cache-ttl = 86400;
        };
      };
      neovim = {
        enable = true;
        defaultEditor = true;
        viAlias = true;
        vimAlias = true;
      };
      nh = {
        enable = true;
        flake = "/home/${meta.username}/infrastructure";
        clean.enable = true;
      };
      nix-ld.enable = true;
      zsh.enable = true;
    };

    # ── Services ──────────────────────────────────────────────────────────
    services = {
      avahi = {
        enable = true;
        nssmdns4 = true;
        nssmdns6 = true;
        openFirewall = true;
      };
      fstrim.enable = true;
      openssh = {
        enable = true;
        settings = {
          PrintLastLog = false;
          PermitRootLogin = "no";
          PasswordAuthentication = false;
        };
      };
    };

    # ── Localization ──────────────────────────────────────────────────────
    time.timeZone = "Europe/Berlin";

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
  };
}
