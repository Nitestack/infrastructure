# ╭──────────────────────────────────────────────────────────╮
# │ Bindings                                                 │
# ╰──────────────────────────────────────────────────────────╯
{
  pkgs,
  config,
  lib,
  meta,
  ...
}:
let
  uwsm = "${lib.getExe pkgs.uwsm} app --";
  mkBind = keys: desc: luaDispatcher: flags: {
    _args = [
      keys
      (lib.generators.mkLuaInline luaDispatcher)
    ]
    ++ lib.optional (flags != { } || desc != "") (
      flags // lib.optionalAttrs (desc != "") { description = desc; }
    );
  };
  bind =
    keys: desc: dispatcher:
    mkBind keys desc dispatcher { };
  exec =
    keys: desc: cmd: flags:
    mkBind keys desc ''hl.dsp.exec_cmd("${uwsm} ${cmd}")'' flags;
  dms = lib.getExe' pkgs.dux-shell "dms";
  dfiles = lib.getExe' pkgs.dux-files "dfiles";
  dmsIpc =
    keys: desc: args: flags:
    exec keys desc "${dms} ipc call ${args}" flags;

  backlight = import ../scripts/backlight.nix {
    inherit pkgs lib meta;
  };
  screenshotDir = "${config.xdg.userDirs.pictures}/Screenshots";
  screenshot =
    keys: desc: mode:
    exec keys desc "${dms} screenshot ${mode} --dir ${lib.escapeShellArg screenshotDir}" { };
  lr = {
    locked = true;
    repeating = true;
  };
  l = {
    locked = true;
  };
in
{
  wayland.windowManager.hyprland.settings.bind = [
    # --- Applications ---
    (exec "SUPER + E" "Open File Manager" dfiles { })
    (exec "SUPER + W" "Open Browser" "zen.desktop" { })

    # --- Screenshots ---
    (screenshot "Print" "Take Screenshot (Select Area)" "")
    (screenshot "SUPER + Print" "Take Screenshot (All Monitors)" "all")
    (screenshot "ALT + Print" "Take Screenshot (Active Window)" "window")
    (screenshot "CTRL + Print" "Take Screenshot (Active Monitor)" "full")
    (exec "SUPER + SHIFT + C" "Pick Screen Color" "${dms} color pick --autocopy" { })

    # --- Focus ---
    (bind "SUPER + H" "Move Focus to Left Window" ''hl.dsp.focus({ direction = "l" })'')
    (bind "SUPER + L" "Move Focus to Right Window" ''hl.dsp.focus({ direction = "r" })'')
    (bind "SUPER + K" "Move Focus to Upper Window" ''hl.dsp.focus({ direction = "u" })'')
    (bind "SUPER + J" "Move Focus to Lower Window" ''hl.dsp.focus({ direction = "d" })'')

    # --- Window State ---
    (bind "SUPER + F" "Toggle Fullscreen" ''hl.dsp.window.fullscreen({ mode = "fullscreen" })'')
    (bind "SUPER + M" "Maximize/Restore Window" ''hl.dsp.window.fullscreen({ mode = "maximized" })'')

    # --- Move Window ---
    (bind "SUPER + ALT + H" "Move Window Left" ''hl.dsp.window.move({ direction = "l" })'')
    (bind "SUPER + ALT + L" "Move Window Right" ''hl.dsp.window.move({ direction = "r" })'')
    (bind "SUPER + ALT + K" "Move Window Upwards" ''hl.dsp.window.move({ direction = "u" })'')
    (bind "SUPER + ALT + J" "Move Window Downwards" ''hl.dsp.window.move({ direction = "d" })'')

    # --- Window Actions ---
    (bind "SUPER + Q" "Close Active Window" "hl.dsp.window.close()")
    (bind "SUPER + C" "Center Window" "hl.dsp.window.center()")
    (bind "SUPER + T" "Toggle Active Window Floating" ''hl.dsp.window.float({ action = "toggle" })'')
    (bind "SUPER + CTRL + SHIFT + h" "Move Workspace to Previous Monitor"
      ''hl.dsp.window.move({ direction = "left" })''
    )
    (bind "SUPER + CTRL + SHIFT + l" "Move Workspace to Next Monitor"
      ''hl.dsp.window.move({ direction = "right" })''
    )

    # --- Scratchpad ---
    (bind "SUPER + S" "Toggle Scratchpad" ''hl.dsp.workspace.toggle_special("magic")'')
    (bind "SUPER + SHIFT + S" "Move Active Window to Scratchpad"
      ''hl.dsp.window.move({ workspace = "special:magic" })''
    )

    # --- Hardware Controls ---
    (exec "XF86MonBrightnessUp" "Increase Screen Brightness" backlight.increase lr)
    (exec "XF86MonBrightnessDown" "Decrease Screen Brightness" backlight.decrease lr)
    (dmsIpc "XF86AudioPlay" "Play/Pause" "mpris playPause" l)
    (dmsIpc "XF86AudioPause" "Play/Pause" "mpris playPause" l)
    (dmsIpc "XF86AudioNext" "Skip to Next Track" "mpris next" l)
    (dmsIpc "XF86AudioPrev" "Return to Previous Track" "mpris previous" l)
    (dmsIpc "XF86AudioRaiseVolume" "Increase Volume" "audio increment 2" lr)
    (dmsIpc "XF86AudioLowerVolume" "Decrease Volume" "audio decrement 2" lr)
    (dmsIpc "XF86AudioMute" "Mute/Unmute Volume" "audio mute" lr)
    (dmsIpc "XF86AudioMicMute" "Mute/Unmute Microphone" "audio micmute" lr)

    # --- Mouse Controls ---
    (mkBind "SUPER + mouse:272" "Move Window" "hl.dsp.window.drag()" { mouse = true; })

    # --- Shell ---
    (dmsIpc "ALT + space" "Toggle App Launcher" "spotlight toggle" { })
    (dmsIpc "SUPER + V" "Toggle Clipboard History" "clipboard toggle" { })
    (dmsIpc "SUPER + TAB" "Toggle Overview" "hypr toggleOverview" { })
    (dmsIpc "CTRL + SHIFT + Escape" "Toggle System Monitor" "processlist toggle" { })
    (dmsIpc "CTRL + SHIFT + Delete" "Toggle Power Menu" "powermenu toggle" { })
  ];
}
