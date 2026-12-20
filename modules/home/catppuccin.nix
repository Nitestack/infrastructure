# ╭──────────────────────────────────────────────────────────╮
# │ Catppuccin                                               │
# ╰──────────────────────────────────────────────────────────╯
{ flake, meta, ... }:
let
  inherit (flake) inputs;
in
{
  imports = [
    inputs.catppuccin.homeModules.catppuccin
  ];
  catppuccin = {
    enable = true;
    autoEnable = true;
    inherit (meta.catppuccin) flavor accent;
    nvim.enable = false;
    gtk.icon.enable = false;
    anki.enable = false;
  };
}
