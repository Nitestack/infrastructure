# ╭──────────────────────────────────────────────────────────╮
# │ LogiOps                                                  │
# ╰──────────────────────────────────────────────────────────╯

# ── Haptic Effect ─────────────────────────────────────────────────────
# 0  = prominent double-click style effect
# 4  = subtle single click
# 8  = strength-preview style vibration sequence
# 1–14 = additional community-discovered patterns
# ── Haptic Strength ───────────────────────────────────────────────────
# subtle = 15, low = 45, medium = 60, high = 100
let
  mkGesture =
    direction: action: extra:
    {
      inherit direction action;
      mode = "OnRelease";
      haptic_effect = 4;
    }
    // extra;
  mkKey =
    direction: keys:
    mkGesture direction {
      type = "Keypress";
      inherit keys;
    } { };
  mkIntervalKey =
    direction: keys:
    mkGesture direction
      {
        type = "Keypress";
        inherit keys;
      }
      {
        mode = "OnInterval";
        interval = 50;
      };
  mkHost =
    direction: host:
    mkGesture direction {
      type = "ChangeHost";
      inherit host;
    } { haptic_effect = 0; };
  mkButton = cid: gestures: {
    inherit cid;
    action = {
      type = "Gestures";
      inherit gestures;
    };
  };
in
{
  services.logiops = {
    enable = true;
    config.devices = [
      {
        name = "MX Master 4";
        dpi = 1200;
        smartshift = {
          on = true;
          threshold = 15;
          default_threshold = 15;
        };
        hiresscroll.hires = true;
        haptic_feedback = {
          enabled = true;
          strength = 60;
          battery_saving = true;
        };
        buttons = [
          (mkButton 196 [
            # 0xc4 — top button behind wheel
            (mkKey "None" [ "KEY_PLAYPAUSE" ])
            (mkKey "Left" [ "KEY_PREVIOUSSONG" ])
            (mkKey "Right" [ "KEY_NEXTSONG" ])
            (mkIntervalKey "Up" [ "KEY_VOLUMEUP" ])
            (mkIntervalKey "Down" [ "KEY_VOLUMEDOWN" ])
          ])
          (mkButton 195 [
            # 0xc3 — extra side button
            (mkKey "None" [
              "KEY_LEFTMETA"
              "KEY_TAB"
            ])
            (mkKey "Left" [
              "KEY_LEFTMETA"
              "KEY_LEFTCTRL"
              "KEY_H"
            ])
            (mkKey "Right" [
              "KEY_LEFTMETA"
              "KEY_LEFTCTRL"
              "KEY_L"
            ])
            (mkKey "Up" [
              "KEY_LEFTALT"
              "KEY_SPACE"
            ])
          ])
          (mkButton 416 [
            # 0x1a0 — thumb pad / gesture area
            (mkHost "Left" 1)
            (mkHost "Right" 2)
          ])
        ];
      }
    ];
  };
}
