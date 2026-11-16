{
  config,
  pkgs,
  inputs,
  ...
}: let
  mod = "CTRL";
in {
  # Configuration stuff ...
  imports = [
  ];

  wayland.windowManager.hyprland = {
    settings = {
      bind =
        [
          "${mod}, RETURN, exec, $terminal"
          "${mod}, Q, killactive"
          "${mod}, D, exec, noctalia msg panel-toggle launcher"

          "SUPER, G, exec, noctalia msg notification-show \"Gaming mode\" \"Enabled\""
          "SUPER, G, submap, gaming"

          "SUPER, M, submap, monitor"

          ",XF86AudioRaiseVolume, exec, wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+"
          ", XF86AudioLowerVolume, exec, wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%-"
          ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ]
        ++ (
          # workspaces
          # binds $mod + [shift +] {1..9} to [move to] workspace {1..9}
          builtins.concatLists (builtins.genList (
              i: let
                ws = i + 1;
              in [
                "${mod}, code:1${toString i}, workspace, ${toString ws}"
                "${mod} SHIFT, code:1${toString i}, movetoworkspace, ${toString ws}"
              ]
            )
            9)
        );
    };

    submaps = {
      gaming = {
        settings = {
          bind = [
            "SUPER, G, exec, noctalia msg notification-show \"Gaming mode\" \"Disabled\""
            "SUPER, G, submap, reset"
          ];
        };
      };

      # Monitor mode switcher - flip the monitor's own OSD esports mode to
      # match before/after picking the matching profile here, or the panel
      # will reject the signal.
      monitor = {
        settings = {
          bind = [
            ", 1, exec, hypr-monitor-mode native"
            ", 1, submap, reset"
            ", 2, exec, hypr-monitor-mode esports-uw"
            ", 2, submap, reset"
            ", 3, exec, hypr-monitor-mode esports-4k"
            ", 3, submap, reset"
            ", escape, submap, reset"
          ];
        };
      };
    };
  };
}
