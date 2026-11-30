{
  description = "SekaiPop — a Quickshell desktop for Hyprland, as a NixOS / Home Manager flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Follow the same nixpkgs as the rest of the flake. Stylix's own module and
    # palette library are used by the bridge in nix/stylix-palette.nix; the
    # integration is opt-in (services.sekaipop.stylix.enable, default false).
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, stylix, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];

      forAllSystems = f: nixpkgs.lib.genAttrs systems (system:
        f {
          inherit system;
          pkgs = nixpkgs.legacyPackages.${system};
        });

      # Bake the flake inputs into the modules so users only need to add one import.
      homeManagerModule = import ./nix/home-manager-module.nix {
        inherit self nixpkgs home-manager stylix;
      };
      nixosModule = import ./nix/nixos-module.nix {
        inherit self nixpkgs home-manager stylix homeManagerModule;
      };
    in
    {
      packages = forAllSystems ({ pkgs, ... }: {
        default = self.packages.${pkgs.system}.sekaipop;
        sekaipop = pkgs.callPackage ./nix/package.nix { };
        hypr-config = pkgs.callPackage ./nix/hypr-config.nix { };
        google-sans-flex = pkgs.callPackage ./nix/google-sans-flex.nix { };
      });

      devShells = forAllSystems ({ pkgs, ... }: {
        default = pkgs.mkShell {
          name = "sekaipop-devshell";
          packages = with pkgs; [
            git
            quickshell
            qt6.qtbase
            qt6.qtdeclarative
            qt6.qtmultimedia
            qt6.qt5compat
            qt6.qtimageformats
            qt6.qtwayland
            qt6.qtshadertools
            jq
            python3
            nodejs
            pnpm
          ];
          shellHook = ''
            echo "SekaiPop dev shell — qs -c sekaipop, shaders/compile-shaders.sh available"
          '';
        };
      });

      checks = forAllSystems ({ pkgs, system, ... }: {
        sekaipop = self.packages.${pkgs.system}.sekaipop;
        hypr-config = self.packages.${pkgs.system}.hypr-config;
        # Evaluates a Stylix-enabled NixOS config and verifies the generated
        # custom-palette / theme / settings files.
        stylix = import ./nix/stylix-check.nix {
          inherit self nixpkgs home-manager stylix system;
        };
      });

      homeManagerModules.default = homeManagerModule;
      nixosModules.default = nixosModule;

      # Aliases for people who prefer an explicit name.
      homeManagerModules.sekaipop = homeManagerModule;
      nixosModules.sekaipop = nixosModule;
    };
}
