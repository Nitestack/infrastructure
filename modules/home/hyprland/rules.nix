# ╭──────────────────────────────────────────────────────────╮
# │ Window and Workspace Rules                               │
# ╰──────────────────────────────────────────────────────────╯
{ config, ... }:
let
  gap =
    config.wayland.windowManager.hyprland.settings.config.general.gaps_out
    + config.wayland.windowManager.hyprland.settings.config.general.border_size;
  pipTitleRegex = "([Pp]icture)[ -]in[ -]([Pp]icture)";

  floatByExactClass = regex: {
    match.class = "^(${regex})$";
    float = true;
  };
  floatByTitle =
    regex: center:
    {
      match.title = "^(${regex})(.*)$";
      float = true;
    }
    // (if center then { inherit center; } else { });
  gameRule =
    match: extra:
    {
      inherit match;
      immediate = true;
      fullscreen = true;
    }
    // extra;
  noscreenshareByExactClass = regex: {
    match.class = "^(${regex})$";
    no_screen_share = true;
  };
in
{
  wayland.windowManager.hyprland.settings.window_rule =
    map floatByExactClass [
      "confirm"
      "file_progress"
      "dialog"
      "org.gnome.Calculator"
      "org.gnome.Decibels"
      "org.gnome.FileRoller"
      "org.gnome.SystemMonitor"
      "org.gnome.Settings"
      "dconf-editor"
    ]
    ++ [
      {
        match.class = "^(xdg-desktop-portal)(.*)$";
        float = true;
      }
      {
        match.class = "^(gcr-prompter)$";
        dim_around = true;
      }

      # Picture-in-Picture
      {
        match.title = "^${pipTitleRegex}$";
        float = true;
        keep_aspect_ratio = true;
        size = [
          "25%"
          "25%"
        ];
        move = [
          "window_w-${toString gap}"
          "window_h-${toString gap}"
        ];
        pin = true;
      }

      (floatByTitle "Open File" false)
      (floatByTitle "Open Folder" false)
      (floatByTitle "File Upload" true)
      (floatByTitle "Select Folder to Upload" true)
      (floatByTitle "Save As" true)

      {
        match.class = ".*";
        suppress_event = "maximize";
      }

      (noscreenshareByExactClass "Bitwarden")
      (noscreenshareByExactClass "io.ente.auth")
      {
        match = {
          class = "^(zen)$";
          title = "^Extension: .* - Bitwarden .*";
        };
        no_screen_share = true;
      }
      {
        match = {
          class = "^(zen)$";
          title = "^Ente Auth .*";
        };
        no_screen_share = true;
      }

      # Game Settings
      (gameRule { class = "^(steam_app_)(.*)$"; } { })
      (gameRule { class = "^(org.vinegarhq.Sober)$"; } { })
      (gameRule { class = "^(Minecraft)(.*)$"; } { })
      {
        match = {
          class = "^(Ryujinx)$";
          title = "^Ryujinx .* - .*";
        };
        immediate = true;
      }
      {
        match.class = "^(Ryujinx)$";
        fullscreen = true;
        idle_inhibit = "focus";
      }

      {
        match.class = "^(dev.duxlabs.files)$";
        float = true;
        size = [
          1000
          700
        ];
        center = true;
      }
    ];
}
