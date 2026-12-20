# ╭──────────────────────────────────────────────────────────╮
# │ Nix Home Manager Configuration                           │
# ╰──────────────────────────────────────────────────────────╯
{
  flake,
  meta,
  config,
  ...
}:
let
  inherit (flake.inputs) self;
in
{
  imports = [
    self.homeModules.ai
    self.homeModules.aix
    self.homeModules.catppuccin
    self.homeModules.direnv
    self.homeModules.eza
    self.homeModules.git
    self.homeModules.helix
    self.homeModules.herdr
    self.homeModules.neovim
    self.homeModules.nh
    self.homeModules.nushell
    self.homeModules.oh-my-posh
  ];

  home = {
    inherit (meta) username;
    homeDirectory = "/home/${meta.username}";
    stateVersion = "26.05";

    shellAliases = {
      cp = "cp -iv";
      lg = "lazygit";
      mv = "mv -iv";
      v = "nvim";
    };
    sessionPath = [
      "${config.home.homeDirectory}/.local/bin"
    ];
  };

  xdg.enable = true;

  news.display = "show";

  programs = {
    bat.enable = true;
    btop.enable = true;
    carapace.enable = true;
    devenv.enable = true;
    fd.enable = true;
    home-manager.enable = true;
    jq.enable = true;
    lazygit.enable = true;
    nix-your-shell.enable = true;
    ripgrep.enable = true;
    vivid.enable = true;
    zoxide = {
      enable = true;
      options = [
        "--cmd"
        "cd"
      ];
    };
    zsh.enable = true;
  };
}
