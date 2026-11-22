{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable/";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/release-26.05";
    nixpkgs-stable-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";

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

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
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
      git-hooks,
      self,
      ...
    }@inputs:
    let
      username = "haruka";

      systems = [
        "aarch64-darwin"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      formatter = forAllSystems (pkgs: pkgs.nixfmt);

      # `nix flake check` runs these; the dev shell installs them as a git pre-commit hook
      checks = forAllSystems (pkgs: {
        pre-commit-check = git-hooks.lib.${pkgs.stdenv.hostPlatform.system}.run {
          src = ./.;
          hooks.nixfmt.enable = true;
        };
      });

      # `nix develop` (or direnv) installs the pre-commit hook into .git/hooks
      devShells = forAllSystems (
        pkgs:
        let
          pre-commit = self.checks.${pkgs.stdenv.hostPlatform.system}.pre-commit-check;
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [ pkgs.nixfmt ] ++ pre-commit.enabledPackages;
            inherit (pre-commit) shellHook;
          };
        }
      );

      # macOS: nix-darwin with Home Manager as a module
      darwinConfigurations.CONSUMERISM = nix-darwin.lib.darwinSystem rec {
        system = "aarch64-darwin";
        specialArgs = {
          inherit inputs username;
          hostname = "CONSUMERISM";
        };
        modules = [
          mac-app-util.darwinModules.default
          home-manager.darwinModules.home-manager
          ./configs/nix-darwin.nix
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = {
                inherit inputs username;
                # Stable darwin channel, plus the custom mac apps from haruka-nur
                pkgs-stable = import nixpkgs-stable-darwin {
                  inherit system;
                  config.allowUnfree = true;
                  overlays = [ haruka-nur.overlays.mac-apps ];
                };
              };
              sharedModules = [ mac-app-util.homeManagerModules.default ];
              users.${username} = import ./configs/home.nix;
            };
          }
        ];
      };

      # Linux (Asahi MacBook): standalone Home Manager
      homeConfigurations."${username}@asahi" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.aarch64-linux;
        extraSpecialArgs = {
          inherit inputs username;
          pkgs-stable = nixpkgs-stable.legacyPackages.aarch64-linux;
        };
        modules = [
          ./configs/home.nix
          ./configs/modules/popos-look.nix
          ./configs/modules/super-as-ctrl.nix
          ./configs/modules/gnome-preferences.nix
          {
            my.poposLook.enable = true;
            my.superAsCtrl.enable = true;
            my.gnomePreferences.enable = true;
          }
        ];
      };
    };
}
