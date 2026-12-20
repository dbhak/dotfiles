{
  pkgs,
  config,
  ...
}: {
  environment.systemPackages = with pkgs; [
  ];

  # Crafty's container runs as a non-root user in the "root" group and relies
  # on host-mounted dirs being group "root" + setgid so it can write to them.
  # See: https://docs.craftycontrol.com/pages/getting-started/installation/docker/
  systemd.tmpfiles.rules = [
    "d /config/crafty/backups 2775 ak root - -"
    "d /config/crafty/logs 2775 ak root - -"
    "d /config/crafty/servers 2775 ak root - -"
    "d /config/crafty/config 2775 ak root - -"
    "d /config/crafty/import 2775 ak root - -"
  ];

  # Enable Podman
  virtualisation.podman.enable = true;
  virtualisation.podman.dockerCompat = true;

  virtualisation.oci-containers.containers = {
    crafty = {
      image = "registry.gitlab.com/crafty-controller/crafty-4:latest";
      ports = [
        "8443:8443"
        "8123:8123"
        "19132:19132/udp"
        "25500-25600:25500-25600"
      ];
      environment = {
        TZ = "Etc/UTC";
      };
      volumes = [
        "/config/crafty/backups:/crafty/backups"
        "/config/crafty/logs:/crafty/logs"
        "/config/crafty/servers:/crafty/servers"
        "/config/crafty/config:/crafty/app/config"
        "/config/crafty/import:/crafty/import"
      ];
      autoStart = true;
    };

    playit = {
      image = "ghcr.io/playit-cloud/playit-agent:2.1";
      extraOptions = ["--network=host"];
      environmentFiles = [config.sops.templates."playit.env".path];
      autoStart = true;
    };
  };

  networking.firewall.allowedTCPPorts = [8443 8123];
  networking.firewall.allowedUDPPorts = [19132];
  networking.firewall.allowedTCPPortRanges = [
    {
      from = 25500;
      to = 25600;
    }
  ];
}
