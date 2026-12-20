{ pkgs, inputs, ... }:
let
  flavor = "mocha";
  accent = "blue";
  catppuccin = {
    inherit flavor accent;
  };
  gtkShade = if flavor == "latte" then "Light" else "Dark";
in
{
  # User Info
  username = "nhan";
  description = "Nhan Pham";
  git = {
    userName = "Nitestack";
    userEmail = "code@npham.de";
  };
  # Fonts
  font = {
    sans = {
      name = "SF Pro Text";
      titleName = "SF Pro Display";
      package = inputs.apple-fonts.packages.${pkgs.stdenv.hostPlatform.system}.sf-pro;
    };
    serif = {
      name = "New York Medium";
      package = inputs.apple-fonts.packages.${pkgs.stdenv.hostPlatform.system}.ny;
    };
    nerd = {
      name = "0xProto Nerd Font";
      monoName = "0xProto Nerd Font Mono";
      propoName = "0xProto Nerd Font Propo";
      packages = with pkgs.nerd-fonts; [
        _0xproto
        iosevka
      ];
    };
    emoji = {
      name = "Noto Color Emoji";
      package = pkgs.noto-fonts-color-emoji;
    };
  };
  # Themes
  inherit catppuccin;
  gtkTheme = {
    name = "Catppuccin-GTK-${pkgs.lib.toSentenceCase accent}-${gtkShade}-Compact";
    package = pkgs.magnetic-catppuccin-gtk.override {
      accent = [ accent ];
      shade = pkgs.lib.toLower gtkShade;
      size = "compact";
      tweaks = [ "macos" ];
    };
  };
  cursorTheme = {
    name = "catppuccin-${flavor}-${accent}-cursors";
    package = pkgs.catppuccin-cursors."${flavor}${pkgs.lib.toSentenceCase accent}";
    size = 24;
  };
  iconTheme = {
    name = "WhiteSur";
    package = pkgs.whitesur-icon-theme.override {
      boldPanelIcons = true;
    };
  };
}
