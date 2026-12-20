{
  description = "Home Manager configuration of ak";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    claude-code = {
      url = "github:sadjow/claude-code-nix";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
      # If using a stable channel you can use `url = "github:nix-community/nixvim/nixos-<version>"`
      # inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Not following our nixpkgs here on purpose: luciole requires
    # wayland-protocols >=1.49 (newer than our nixos-26.05 pin has), and
    # using its own nixpkgs pin lets us hit its Cachix binary cache below.
    luciole.url = "github:noctalia-dev/luciole";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    ...
  } @ inputs: let
    systemSettings = {
      system = "x86_64-linux"; # system arch
      hostname = "white-dwarf"; # hostname
      profile = "personal";
      device = "desktop";
    };

    userSettings = rec {
      username = "ak";
      email = "atharva.s.kapare@gmail.com"; #Used by some configurations, like git
    };

    system = "x86_64-linux";
    # pkgs = nixpkgs.legacyPackages.${system};
    pkgs = import nixpkgs {
      system = system;
      config.allowUnfree = true;
    };
  in {
    # imports = [
    #   ./profiles/personal # (2)
    # ];

    homeConfigurations =
      nixpkgs.lib.genAttrs ["ak"]
      (username:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit userSettings;
            inherit inputs;
          };
          modules = [
            ./users/${username}/home.nix
          ];
        });

    nixosConfigurations =
      nixpkgs.lib.genAttrs ["white-dwarf" "red-giant" "pandora" "milano"]
      (hostName:
        nixpkgs.lib.nixosSystem {
          system = systemSettings.system;
          modules = [
            {networking.hostName = hostName;}
            ./device/${hostName}/configuration.nix
          ];
          specialArgs = {
            # pass config variables from above
            inherit systemSettings;
            inherit userSettings;
            inherit inputs;
          };
        });
  };
}
