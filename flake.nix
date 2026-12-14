{
  description = "Lenn's NixOS system configs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    continuwuity = {
      url = "path:/home/lennsteenbergen/matrix-continuwuity";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ocnix.url = "github:albertov/opencode-nix";
    opencode.url = "github:sst/opencode";
    copyparty = {
      url = "github:9001/copyparty";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, continuwuity, copyparty, helium, home-manager, sops-nix, spicetify-nix, ocnix, opencode, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations = {
        thinkpad-nixos = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/thinkpad-nixos/configuration.nix
            sops-nix.nixosModules.sops
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit spicetify-nix helium; };
                users.lennsteenbergen = import ./home;
              };
            }
          ];
        };

        server = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit opencode; };
          modules = [
            ./hosts/server/configuration.nix
            sops-nix.nixosModules.sops
            copyparty.nixosModules.default
            { nixpkgs.overlays = [ copyparty.overlays.default ]; }
            {
              services.matrix-continuwuity.package =
                continuwuity.packages.${system}.default;
            }
            ocnix.nixosModules.opencode
            { nixpkgs.overlays = [ ocnix.overlays.default ]; }
          ];
        };
      };
    };
}
