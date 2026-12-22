# ╭──────────────────────────────────────────────────────────╮
# │ Theme                                                    │
# ╰──────────────────────────────────────────────────────────╯
{ meta, ... }:
let
  inherit (meta)
    font
    cursorTheme
    gtkTheme
    iconTheme
    ;
in
{
  home = {
    pointerCursor = cursorTheme // {
      enable = true;
      gtk.enable = true;
      hyprcursor.enable = true;
    };
    sessionVariables.GTK_THEME = gtkTheme.name;
  };

  gtk = {
    inherit iconTheme;
    enable = true;
    colorScheme = "dark";
    theme = gtkTheme;
    font = {
      inherit (font.sans) name package;
    };
  };
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "kvantum";
  };

  fonts.fontconfig.defaultFonts = {
    serif = [ font.serif.name ];
    sansSerif = [ font.sans.name ];
    monospace = [
      font.nerd.name
      font.nerd.monoName
      font.nerd.propoName
    ];
    emoji = [ font.emoji.name ];
  };

  dconf.settings =
    let
      gtk_settings = {
        show-hidden = true;
        sort-directories-first = true;
        startup-mode = "cwd";
      };
    in
    {
      "org/gnome/desktop/interface" = {
        clock-format = "24h";
        document-font-name = font.serif.name;
        font-antialiasing = "rgba";
        font-hinting = "full";
        monospace-font-name = font.nerd.monoName;
        show-battery-percentage = true;
      };
      "org/gnome/desktop/wm/preferences" = {
        titlebar-uses-system-font = false;
        titlebar-font = font.sans.titleName;
      };
      "org/gnome/calculator".show-thousands = true;
      "org/gtk/settings/file-chooser" = gtk_settings;
      "org/gtk/gtk4/settings/file-chooser" = gtk_settings;
    };
}
