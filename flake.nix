# SPDX-License-Identifier: GPL-2.0-or-later
{
  description = "Plasma Terminal Widget - a real terminal emulator as a KDE Plasma 6 widget";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.callPackage ./nix/package.nix { };
          plasma-terminal-widget = self.packages.${system}.default;
        });

      nixosModules = {
        default = import ./nix/nixos-module.nix;
        plasma-terminal-widget = self.nixosModules.default;
      };

      # `nix develop` for building by hand with CMake, as in README.md.
      devShells = forAllSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShell {
            packages = with pkgs; [ cmake ] ++ (with kdePackages; [
              qtbase
              qtdeclarative
              qt5compat
              kcoreaddons
              kpty
            ]);
          };
        });
    };
}
