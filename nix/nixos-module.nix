# SPDX-License-Identifier: GPL-2.0-or-later
#
# NixOS module: services.plasma-terminal-widget.enable = true;
#
# Import it from your flake, e.g. in /etc/nixos/flake.nix:
#
#   inputs.plasma-terminal-widget.url = "path:/home/nix/plasma-terminal-widget";
#   # or, once pushed: "github:Cir0cuit/plasma-terminal-widget"
#
# and add plasma-terminal-widget.nixosModules.default to the modules list.
# See the "NixOS" section of README.md.
{ config, lib, pkgs, ... }:

let
  cfg = config.services.plasma-terminal-widget;
in
{
  options.services.plasma-terminal-widget.enable =
    lib.mkEnableOption "the Plasma Terminal widget (terminal emulator as a Plasma 6 plasmoid)";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      (pkgs.callPackage ./package.nix { })
    ];
  };
}
