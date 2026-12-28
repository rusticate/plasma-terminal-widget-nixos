# SPDX-License-Identifier: GPL-2.0-or-later
#
# Nix package for the Plasma Terminal Widget.
#
# install.sh cannot work on NixOS: Qt's QML import path
# (qmake6 -query QT_INSTALL_QML) points into the read-only /nix/store, so
# `sudo cmake --install` has nowhere writable to put the QML module.
# This package instead installs both halves into one closure:
#
#   $out/lib/qt-6/qml/io/github/cir0cuit/plasmaterminal/core/   (the engine)
#   $out/share/plasma/plasmoids/io.github.cir0cuit.plasmaterminal/ (the applet)
#
# Both locations are already on plasmashell's search paths on NixOS:
# /run/current-system/sw/lib/qt-6/qml is in QML2_IMPORT_PATH and
# /run/current-system/sw/share is in XDG_DATA_DIRS whenever the package is
# in environment.systemPackages (or a nix profile). No wrapping of
# plasmashell is needed.
{ lib, stdenv, cmake, kdePackages }:

let
  src = lib.cleanSourceWith {
    src = ../.;
    filter = path: _type:
      let name = baseNameOf path; in
      name != ".git" && name != "build" && !(lib.hasPrefix "result" name);
  };
in
stdenv.mkDerivation {
  pname = "plasma-terminal-widget";
  # Keep in sync with project(...) VERSION in ../CMakeLists.txt and
  # "Version" in ../package/metadata.json.
  version = "1.2.0";

  inherit src;

  nativeBuildInputs = [ cmake ];

  # Qt 6.5+ (Core, Gui, Qml, Quick, Widgets, DBus, Core5Compat) and KF6
  # (CoreAddons, Pty), matching CMakeLists.txt.
  buildInputs = with kdePackages; [
    qtbase
    qtdeclarative
    qt5compat
    kcoreaddons
    kpty
  ];

  cmakeFlags = [
    "-DPT_BUILD_HARNESS=OFF"
    # placeholder, not $out: cmakeFlags are not shell-expanded.
    "-DPT_QMLDIR=${placeholder "out"}/lib/qt-6/qml"
  ];

  postInstall = ''
    # The applet half. Upstream install.sh puts this in the user's home
    # with kpackagetool6; on NixOS it belongs in the closure next to the
    # engine, in share/plasma/plasmoids. postInstall runs in the build
    # directory, so take the files from the unpacked source in the store.
    install -d $out/share/plasma/plasmoids/io.github.cir0cuit.plasmaterminal
    cp -r ${src}/package/. $out/share/plasma/plasmoids/io.github.cir0cuit.plasmaterminal/
  '';

  # A QML plugin + plasmoid, not an application: plasmashell provides the
  # Qt runtime environment, so there is nothing to wrap.
  dontWrapQtApps = true;

  meta = {
    description = "A real terminal emulator as a KDE Plasma 6 widget";
    homepage = "https://github.com/Cir0cuit/plasma-terminal-widget";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "plasmashell"; # no own binary; loaded by plasmashell
  };
}
