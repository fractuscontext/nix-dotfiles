{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    nixpkgs-stable.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";
    nixpkgs-stable-darwin.url = "https://channels.nixos.org/nixpkgs-26.05-darwin/nixexprs.tar.zst";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    haruka-nur = {
      url = "github:fractuscontext/nix-nur";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mac-app-util = {
      url = "github:hraban/mac-app-util";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    xremap-flake = {
      url = "github:xremap/nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-stable,
      nixpkgs-stable-darwin,
      home-manager,
      nix-darwin,
      mac-app-util,
      haruka-nur,
      ...
    }@inputs:
    let
      username = "haruka";
    in
    {
      # MacBook on macOS: nix-darwin, with Home Manager as a module
      darwinConfigurations.CONSUMERISM = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit username; };
        modules = [
          mac-app-util.darwinModules.default
          home-manager.darwinModules.home-manager
          ./profiles-darwin/CONSUMERISM/darwin.nix
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [ mac-app-util.homeManagerModules.default ];
              users.${username} = ./profiles-hm/macbook-user;
              extraSpecialArgs = {
                inherit username;
                pkgs-stable = import nixpkgs-stable-darwin {
                  system = "aarch64-darwin";
                  config.allowUnfree = true;
                  overlays = [ haruka-nur.overlays.mac-apps ];
                };
              };
            };
          }
        ];
      };

      # MacBook on Asahi Linux: standalone Home Manager
      homeConfigurations."${username}@asahi" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.aarch64-linux;
        extraSpecialArgs = {
          inherit inputs username;
          pkgs-stable = nixpkgs-stable.legacyPackages.aarch64-linux;
        };
        modules = [
          ./profiles-hm/macbook-user
          { home.homeDirectory = "/home/${username}"; } # nix-darwin sets this on the Mac
        ];
      };

      # `nix fmt`
      formatter = nixpkgs.lib.genAttrs [ "aarch64-darwin" "aarch64-linux" ] (
        system: nixpkgs.legacyPackages.${system}.nixfmt-tree
      );
    };
}
