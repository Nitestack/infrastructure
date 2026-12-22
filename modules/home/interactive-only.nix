# ╭──────────────────────────────────────────────────────────╮
# │ Interactive Only Home Manager Configuration              │
# ╰──────────────────────────────────────────────────────────╯
{
  flake,
  ...
}:
let
  inherit (flake.inputs) self;
in
{
  imports = [
    self.homeModules.languages
  ];

  programs = {
    git.signing = {
      format = "ssh";
      key = "~/.ssh/git_signing_ed25519.pub";
    };
    java.enable = true;
    zathura.enable = true;
  };
}
