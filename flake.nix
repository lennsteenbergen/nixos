{
  description = "Lenn's NixOS system configs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    continuwuity = {
      url = "path:/home/lennsteenbergen/matrix-continuwuity";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    copyparty = {
      url = "github:9001/copyparty";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs = { nixpkgs, continuwuity, copyparty, sops-nix, ... }:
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
          ];
        };

        server = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/server/configuration.nix
            sops-nix.nixosModules.sops
            copyparty.nixosModules.default
            { nixpkgs.overlays = [ copyparty.overlays.default ]; }
            {
              services.matrix-continuwuity.package =
                continuwuity.packages.${system}.default;
            }
          ];
        };
      };
    };
}
