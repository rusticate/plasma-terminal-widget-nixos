# AGENTS.md

Instructions for AI coding agents (and humans) adapting this repository to a
user's own OS. Read this before editing; end-user setup lives in
[SETUP.md](SETUP.md), widget usage in [README.md](README.md).

## What this repo is

- A KDE Plasma 6 terminal widget (upstream project, GPL-2.0-or-later).
- Nix packaging (`nix/`, `flake.nix`) used on NixOS.
- A "rice" of dotfiles (`dotfiles/`) and installer scripts (`scripts/`) for a
  pink/black transparent terminal desktop: Konsole scheme, fastfetch layout,
  Neovim and OpenCode themes.

## Layout map

| Path | Contents |
|---|---|
| `package/` | The plasmoid (QML applet, settings pages, `metadata.json`) |
| `src/` | The C++ QML module (`io.github.cir0cuit.plasmaterminal.core`) |
| `lib/` | Vendored Konsole/QMLTermWidget terminal core (GPL) |
| `test/` | Standalone harness, engine tests (`unit/`, run by ctest), update-route tests |
| `nix/` | `package.nix` (Nix package), `nixos-module.nix` |
| `dotfiles/` | fastfetch, Konsole, Neovim, OpenCode configs |
| `scripts/` | `install-dotfiles.sh`, `setup-widgets.py` |
| `install.sh`/`update.sh`/`uninstall.sh` | Generic Linux install (non-NixOS) |

## Support matrix

| Platform | Widget | Dotfiles |
|---|---|---|
| NixOS + Plasma 6 | `nix/package.nix` via the flake module (primary path) | full |
| Other Linux + Plasma 6 (Fedora, Debian, Ubuntu, Arch) | README dependencies + `./install.sh` | full |
| Other OS (macOS, Windows) | not supported (needs Plasma 6) | partial: nvim/opencode/fastfetch configs are portable, but `install-dotfiles.sh` targets XDG paths on Linux and the Konsole step is a no-op |

## How to adapt to a user's OS

1. **Identify the environment** before changing anything:
   `cat /etc/os-release`, `echo $XDG_CURRENT_DESKTOP`, `plasmashell --version`,
   `qmake6 -query QT_VERSION QT_INSTALL_QML`.
2. **Widget on non-NixOS Linux:** do not use `nix/`. Install the dependencies
   listed in README.md for that distro, then `./install.sh` (builds with CMake,
   installs the engine to Qt's QML dir with sudo, the applet per-user with
   `kpackagetool6`).
3. **Widget on NixOS:** use the flake module (`services.plasma-terminal-widget.enable`).
   Never run `install.sh` there: Qt's QML path is inside the read-only
   `/nix/store`. Build/test with `nix build .#default`.
4. **Dotfiles:** run `./scripts/install-dotfiles.sh`. It backs up replaced
   files and merges (not overwrites) the OpenCode `cli.json`.
5. **Desktop widgets:** `./scripts/setup-widgets.py --dry-run` first, then
   without the flag. It stops/restarts `plasma-plasmashell.service` and edits
   `~/.config/plasma-org.kde.plasma.desktop-appletsrc`.

## Conventions

- Never hardcode a user's home directory or username; the shipped scripts
  already use `$HOME`/XDG.
- Keep `dotfiles/` free of secrets and machine-specific paths.
- Always make a timestamped backup before rewriting a user config (the
  scripts do).
- Test scripts against a copy of the config (`--write-to`, a fake `$HOME`)
  before touching the live system.
- Preserve unrelated settings when merging a JSON/INI config.
- Unauthenticated `sudo` is needed for the widget's system-wide QML module and
  `nixos-rebuild`; don't try to work around it.

## Gotchas already hit (don't rediscover them)

- **NixOS has no `/bin/bash`** (only `/bin/sh`). Widget shell programs must be
  `/run/current-system/sw/bin/bash`.
- **Qt QML import path on NixOS** is in `/nix/store`; the package installs the
  engine into its own `lib/qt-6/qml` and relies on `QML2_IMPORT_PATH`.
- **CMake `$out` doesn't expand in `cmakeFlags`** in a Nix derivation; use
  `${placeholder "out"}`.
- **plasmashell rewrites `appletsrc` on exit**: stop it before editing.
- **appletsrc keys are nested like `[Containments][717][Applets][752]`**:
  regexes must not anchor a closing `]` at the end.
- **Widget transparency** comes from the widget's own *Terminal opacity*
  setting, not from a Konsole scheme's `Opacity=` (the engine ignores it).
- **Konsole caches the colour scheme per session**: existing tabs stay opaque
  after a scheme change; open a new tab or restart Konsole.
- **fastfetch JSON:** the command module's script field is `text`; `{icon}`
  in a module `key` inserts the default Nerd Font icon; `logo.txt` is the
  pink ANSI logo the default config uses (swap the `logo` block to use the
  stock distro logo instead).
- **Nerd Font glyphs** (fastfetch icons, widget labels) need a Nerd Font in
  the terminal, e.g. `fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];`.
- **KDE locale warnings** in bash: add the KDE Formats locale to
  `i18n.supportedLocales`.
- **Password-per-open `sudoedit`**: sudo caches per TTY; a scoped
  `NOPASSWD: sudoedit /etc/nixos/configuration.nix` rule removes the prompt
  (see SETUP.md; document the trade-off with the user).

## Verification checklist

- `nix build .#default` (NixOS path) or `./install.sh` then restart plasmashell.
- Widget shows a live shell; typing works; `TERM=xterm-256color`.
- `./scripts/install-dotfiles.sh` twice in a row: second run only makes backups.
- `./scripts/setup-widgets.py --dry-run` shows no changes when already configured.
- fastfetch renders with the default logo and no wrap in the widget width.
