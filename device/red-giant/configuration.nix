# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  config,
  pkgs,
  systemSettings,
  userSettings,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # /etc/nixos/hardware-configuration.nix
    ../common.nix
    ../../programs/claude-code
  ];

  environment.systemPackages = [
    pkgs.kdePackages.qtsvg
    pkgs.kdePackages.qtmultimedia
    pkgs.kdePackages.qtvirtualkeyboard
    (pkgs.callPackage ../../systemPackages/sddm-astronaut-theme {
      theme = "black_hole";
    })

    # For my llm fix:
    pkgs.opencode
    pkgs.hello

    # For zsa keyboards:
    pkgs.keymapp
    pkgs.zsa-udev-rules
    pkgs.wally-cli

    pkgs.teamspeak6-client

    pkgs.rpi-imager

    pkgs.mpv

    (pkgs.prismlauncher.override {
      jdks = [pkgs.jdk21 pkgs.jdk17 pkgs.jdk8];
    })
    pkgs.javaPackages.compiler.temurin-bin.jdk-25
    pkgs.javaPackages.compiler.temurin-bin.jdk-17
  ];

  # Simple NTFS mount configuration
  # fileSystems."/mnt/hdd" = {
  #   device = "/dev/disk/by-uuid/3E480BA4480B59D3";
  #   fsType = "ntfs-3g";
  #   options = [ "nofail" "rw" ];
  # };

  programs = {
    xwayland = {
      enable = true;
    };
    hyprland = {
      enable = true;
    };
    steam = {
      enable = true;
      remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
      localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
    };
  };

  #  services.xserver.enable = true;
  #  services.xserver.displayManager.gdm.enable = true;
  #  services.desktopManager.gnome.enable = true;

  services = {
    mullvad-vpn.enable = true;
    displayManager = {
      defaultSession = "hyprland";

      sddm = {
        enable = true; # Enable SDDM.
        package = pkgs.kdePackages.sddm;
        extraPackages = with pkgs; [
          kdePackages.qtsvg
          kdePackages.qtmultimedia
          kdePackages.qtvirtualkeyboard
        ];
        # weston (SDDM's wayland greeter backend) crashes on boot with this
        # dual-GPU setup: "weston_drm_format_add_modifier: Assertion
        # '!weston_drm_format_has_modifier(format, modifier)' failed", which
        # kills the greeter and leaves a black screen while the service
        # stays "active". The X11 greeter avoids weston entirely; it does
        # not affect launching a Hyprland/Wayland session after login.
        wayland.enable = false;
        theme = "sddm-astronaut-theme";
        settings = {
          Theme = {
            CursorTheme = "Bibata-Modern-Ice";
          };
        };
      };
    };
    # desktopManager.gnome.enable = true;

    xserver = {
      enable = true;
      # windowManager.gnome = {
      #   enable = true;
      #   extraPackages = with pkgs; [
      #     rofi
      #   ];
      # };
      videoDrivers = ["amdgpu"];
    };
  };

  hardware = {
    graphics.enable = true;
    # graphics.enable32Bit = true;
    keyboard.zsa.enable = true;
  };
}
