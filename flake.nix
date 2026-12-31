{
  description = "Self-contained personal Nix package flake (x86_64-linux)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    home-manager,
    flake-parts,
    ...
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["x86_64-linux"];

      imports = [
        ./treefmt.nix
      ];

      perSystem = {system, ...}: let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

        antigravityPackages = import ./packages/antigravity {
          inherit pkgs;
        };

        t3Packages = import ./packages/t3code {
          inherit pkgs system;
          lib = pkgs.lib;
        };

        zenPackages = import ./packages/zen-browser {
          inherit pkgs system;
        };
      in {
        _module.args.pkgs = pkgs;

        packages =
          {
            ab-download-manager = pkgs.callPackage ./packages/ab-download-manager/default.nix {};
            altersend = pkgs.callPackage ./packages/altersend/default.nix {};
            brave-origin = pkgs.callPackage ./packages/brave-origin/default.nix {};
            fladder = pkgs.callPackage ./packages/fladder/default.nix {};
            opencode = pkgs.callPackage ./packages/opencode/default.nix {};
            teledrive = pkgs.callPackage ./packages/teledrive/default.nix {};
          }
          // antigravityPackages
          // t3Packages
          // zenPackages;

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            curl
            gh
            gnused
            jq
            nix-prefetch-github
            python3
            yq
          ];
        };
      };

      flake = {
        nixosModules = rec {
          t3code = import ./modules/nixos/t3code.nix {inherit self;};
          default = t3code;
        };

        homeModules = rec {
          zen-browser = import ./modules/home-manager/zen-browser {
            inherit self home-manager;
            name = "beta";
          };
          zen-twilight = import ./modules/home-manager/zen-browser {
            inherit self home-manager;
            name = "twilight";
          };
          default = zen-browser;
        };
      };
    };
}
