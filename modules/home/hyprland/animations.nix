# ╭──────────────────────────────────────────────────────────╮
# │ Animations                                               │
# ╰──────────────────────────────────────────────────────────╯
let
  bezier = name: p1: p2: {
    _args = [
      name
      {
        type = "bezier";
        points = [
          p1
          p2
        ];
      }
    ];
  };
  anim =
    leaf: speed: bezier: style:
    {
      inherit leaf speed bezier;
      enabled = true;
    }
    // (if style != null then { inherit style; } else { });
in
{
  wayland.windowManager.hyprland.settings = {
    curve = [
      (bezier "emphasizedDecel" [ 0.05 0.7 ] [ 0.1 1.0 ])
      (bezier "emphasizedAccel" [ 0.3 0.0 ] [ 0.8 0.15 ])
      (bezier "standardDecel" [ 0 0 ] [ 0 1 ])
      (bezier "menu_decel" [ 0.1 1.0 ] [ 0.0 1.0 ])
      (bezier "menu_accel" [ 0.52 0.03 ] [ 0.72 0.08 ])
      (bezier "stall"
        [
          1
          (-0.1)
        ]
        [ 0.7 0.85 ]
      )
    ];

    animation = [
      (anim "windowsIn" 3 "emphasizedDecel" "popin 80%")
      (anim "fadeIn" 3 "emphasizedDecel" null)
      (anim "windowsOut" 2 "emphasizedDecel" "popin 90%")
      (anim "fadeOut" 2 "emphasizedDecel" null)
      (anim "windowsMove" 3 "emphasizedDecel" "slide")
      (anim "border" 10 "emphasizedDecel" null)

      (anim "layersIn" 2.7 "emphasizedDecel" "popin 93%")
      (anim "layersOut" 2.4 "menu_accel" "popin 94%")

      (anim "fadeLayersIn" 0.5 "menu_decel" null)
      (anim "fadeLayersOut" 2.7 "stall" null)

      (anim "workspaces" 7 "menu_decel" "slide")
      (anim "specialWorkspaceIn" 2.8 "emphasizedDecel" "slidevert")
      (anim "specialWorkspaceOut" 1.2 "emphasizedAccel" "slidevert")

      (anim "zoomFactor" 3 "standardDecel" null)
    ];
  };
}
