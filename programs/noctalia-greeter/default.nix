{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    inputs.noctalia-greeter.nixosModules.default
  ];

  # greetd-based greeter that lists every installed Wayland session
  # (Hyprland, niri, ...) and lets you pick one at login - the login-time
  # equivalent of "defaultSession", just interactive instead of fixed.
  services.displayManager.noctalia-greeter = {
    enable = true;
    package = inputs.noctalia-greeter.packages.${pkgs.system}.default;
    settings = {
      session.default = "hyprland";
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
        path = pkgs.bibata-cursors;
      };
    };
  };
}
