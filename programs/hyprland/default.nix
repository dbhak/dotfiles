{
  config,
  pkgs,
  inputs,
  ...
}: let
  mod = "ALT";

  # The Dell AW3926QW also has OSD "esports" modes that drop resolution for
  # more refresh. The monitor's own panel timing only changes when you flip
  # it in the OSD - these profiles just make the GPU send a matching signal.
  # Switch both sides together (see hypr-monitor-mode) or you'll get "input
  # timing not supported" on the monitor.
  monitorProfiles = {
    # native 5k2k, bitdepth 10 needed for HDR; Hyprland auto-switches to HDR for fullscreen HDR apps
    native = "DP-1,5120x2160@165,0x0,1.333333,bitdepth,10";
    esports-uw = "DP-1,2560x1080@330,0x0,1";
    esports-4k = "DP-1,3840x2160@165,0x0,1.333333";
  };

  hypr-monitor-mode = pkgs.writeShellScriptBin "hypr-monitor-mode" ''
    set -euo pipefail
    case "$1" in
      native)
        mode=${pkgs.lib.escapeShellArg monitorProfiles.native}
        label="Native 5120x2160@165 - set monitor OSD to normal mode"
        ;;
      esports-uw)
        mode=${pkgs.lib.escapeShellArg monitorProfiles.esports-uw}
        label="Esports 2560x1080@330Hz - set monitor OSD to esports mode 1"
        ;;
      esports-4k)
        mode=${pkgs.lib.escapeShellArg monitorProfiles.esports-4k}
        label="Esports 3840x2160@165Hz - set monitor OSD to esports mode 2"
        ;;
      *)
        echo "Usage: hypr-monitor-mode {native|esports-uw|esports-4k}" >&2
        exit 1
        ;;
    esac
    hyprctl keyword monitor "$mode"
    noctalia msg notification-show "Monitor mode" "$label"
  '';
in {
  # Configuration stuff ...
  imports = [
    ../noctalia
    ../luciole
    ./keybinds.nix
    ./gtk.nix
  ];

  home.packages = [hypr-monitor-mode pkgs.udiskie];

  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    settings = {
      "$terminal" = "alacritty";
      "$fileManager" = "luciole";

      monitor = [
        monitorProfiles.native
        ",preferred,auto,auto"
      ];

      # Let XWayland apps (Steam, games) render at native res instead of being upscaled
      xwayland = {
        force_zero_scaling = true;
      };

      animations = {
        enabled = false;
      };
      env = [
        "XCURSOR_THEME,Bibata-Modern-Classic"
        "XCURSOR_SIZE,24"
        "HYPRCURSOR_THEME,Bibata-Modern-Classic"
        "HYPRCURSOR_SIZE,24"
        # Electron/Chromium apps (Discord etc.) run native Wayland so they scale sharply
        "NIXOS_OZONE_WL,1"
        # Steam runs under XWayland (zero-scaled), so scale its UI to match the monitor
        "STEAM_FORCE_DESKTOPUI_SCALING,1.333333"
      ];
      exec-once = [
        "hyprctl setcursor Bibata-Modern-Classic 24"
        "udiskie"
      ];
    };
  };
}
