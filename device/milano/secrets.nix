{
  inputs,
  config,
  ...
}: {
  imports = [inputs.sops-nix.nixosModules.sops];

  sops.defaultSopsFile = ../../secrets/milano/secrets.yaml;
  sops.age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];

  sops.secrets.playitgg_secret_key = {};

  sops.templates."playit.env".content = ''
    SECRET_KEY=${config.sops.placeholder.playitgg_secret_key}
  '';
}
