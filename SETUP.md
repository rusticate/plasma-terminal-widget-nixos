# Complete NixOS pink-transparent setup

Everything in this guide is what this repository was used to set up on a
NixOS + KDE Plasma 6 machine: the [Plasma Terminal Widget](README.md) as a
declarative NixOS package, two preconfigured desktop widgets (a
`configuration.nix` editor terminal and a fastfetch terminal), a
transparent Konsole, a pink/black fastfetch with Nerd Font icons, a pink
transparent Neovim theme, and a transparent pink OpenCode theme.

Steps 1–2 need `sudo`/`nixos-rebuild`. Everything survives reboots: all of
it is files (NixOS configuration, XDG configs, Plasma layout), and running
sessions simply reload from those files on startup.

## 1. Prerequisites

- NixOS with flakes enabled and KDE Plasma 6 (`services.desktopManager.plasma6`)
- `git`, `python3`, Neovim (for the editor widget)
- A Nerd Font for the fastfetch/widget icons, e.g. in `configuration.nix`:

```nix
fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
```

## 2. Install the widget declaratively

In your flake (`/etc/nixos/flake.nix` or your own flake), add this repo as
an input following *your* nixpkgs (this matters: the engine must be built
against the same Qt as your plasmashell), and import its module:

```nix
inputs.plasma-terminal-widget = {
  url = "github:rusticate/plasma-terminal-widget-nixos";
  inputs.nixpkgs.follows = "nixpkgs";
};
# in nixosConfigurations.<host>.modules:
inputs.plasma-terminal-widget.nixosModules.default
```

(Cloned this repo locally instead? Use `url = "path:/home/you/plasma-terminal-widget";`
— but then keep that checkout around, rebuilds read it. The GitHub URL is
recommended for anyone else.)

In your NixOS configuration:

```nix
services.plasma-terminal-widget.enable = true;
```

Rebuild and restart the shell:

```bash
sudo nixos-rebuild switch --flake /etc/nixos#<your-host>
systemctl --user restart plasma-plasmashell.service
```

If you previously installed the widget from *Get New Widgets*, remove the
per-user copy first (it shadows the system one):

```bash
kpackagetool6 --type Plasma/Applet --remove io.github.cir0cuit.plasmaterminal
```

Two optional but recommended system tweaks:

```nix
# If KDE's language (Formats in plasma-localerc) is e.g. en_GB.UTF-8,
# generate it or bash prints setlocale warnings at every startup:
i18n.supportedLocales = [ "C.UTF-8/UTF-8" "en_US.UTF-8/UTF-8" "en_GB.UTF-8/UTF-8" ];

# Let the editor widget open configuration.nix via sudoedit+nvim with no
# password prompt. Scoped to that one file/edit action only; every other
# sudo use (including nixos-rebuild) still asks for your password.
# Trade-off: anything running as your user can rewrite that file without
# a prompt. Remove this block if that is not acceptable on your machine.
security.sudo.extraRules = [{
  users = [ "<you>" ];
  commands = [{
    command = "sudoedit /etc/nixos/configuration.nix";
    options = [ "NOPASSWD" ];
  }];
}];
```

## 3. Dotfiles (fastfetch, Konsole, Neovim, OpenCode themes)

```bash
./scripts/install-dotfiles.sh
```

This installs, with timestamped backups of anything it replaces:

| Source | Destination |
|---|---|
| `dotfiles/fastfetch/config.jsonc` + `logo.txt` | `~/.config/fastfetch/` |
| `dotfiles/konsole/BreezeTransparent.colorscheme` | `~/.local/share/konsole/` (+ assigns it to your default Konsole profile) |
| `dotfiles/nvim/init.lua` + `colors/pinkish.vim` | `~/.config/nvim/` |
| `dotfiles/opencode/themes/pink-transparent.json` | `~/.config/opencode/themes/` (+ merges `theme.name = "pink-transparent"`, `mode = "dark"` into `cli.json`, preserving your other settings) |

Notes:

- Fastfetch runs from your fish `interactiveShellInit` (or wherever you
  call it); restart the shell afterwards.
- Konsole transparency applies to *new* sessions. Sessions started before
  the scheme change keep their cached opaque scheme — open a new tab or
  restart Konsole. The same applies inside Plasma widgets (see below).
- The script also strips Konsole's UI chrome: it hides the menubar and
  toolbars (by adding Konsole's own `--hide-menubar --hide-toolbars` flags
  to an override of its desktop entry in `~/.local/share/applications/`;
  `Ctrl+Shift+M` or the View menu can bring them back for a window) and
  hides the scrollbar (`ScrollBarPosition=2` in the profile). The tab bar
  is kept on purpose; add `--hide-tabbar` to the override if you prefer
  shortcut-only tabs. The window title bar and border
  are drawn by KWin, not Konsole: remove them with a KWin window rule if
  you want ("No titlebar and frame" → Force Yes) or Alt+F3 → More Actions
  → Configure Special Application Settings.
- OpenCode watches `cli.json` and reloads live; `/reload` forces it.

## 4. The two desktop widgets

```bash
./scripts/setup-widgets.py --dry-run   # preview
./scripts/setup-widgets.py             # backs up appletsrc, restarts plasmashell
```

This creates (or reconfigures, if present) two Terminal widgets on your
primary desktop:

| | Editor widget | Fastfetch widget |
|---|---|---|
| Size/position (1920×1080) | 1152×512 at (80, 80) | 1152×400 at (80, 612) |
| Shell | `/run/current-system/sw/bin/bash` (NixOS has no `/bin/bash`) | same |
| Working directory | `/etc/nixos` | home |
| Startup command | `VISUAL=nvim EDITOR=nvim sudoedit /etc/nixos/configuration.nix` | `while true; do clear; fastfetch; sleep 10; done` |
| Appearance | translucent frame, JetBrainsMono Nerd Font Mono, terminal opacity 0.7 | same, opacity 0.75, 9pt |

On load, the editor widget opens `configuration.nix` in Neovim (pink
transparent theme; `:w` writes back through sudoedit, `:qa` returns to a
bash prompt in `/etc/nixos` ready for a rebuild). The fastfetch widget
refreshes itself every 10 seconds (`--refresh SECONDS`, `0` runs it once),
so clock, uptime and memory stay live; `Ctrl+C` stops the loop and leaves a
prompt. Re-running the script never overwrites opacities you tuned in the
widget's settings dialog.

Manual equivalent: add two Terminal widgets from *Add Widgets…*, then
right-click each → *Configure Terminal…* and set the fields above. Note
the widget's transparency is its own **Terminal opacity** setting under
Appearance — a Konsole colour scheme's `Opacity=` is honoured by Konsole
but ignored by the widget engine.

## 5. Verify after a reboot

Everything above is file-based, so a reboot just reloads it: widgets
auto-start (editor opens nvim with no password prompt if you kept the
sudoedit rule, fastfetch prints), Konsole sessions are transparent,
OpenCode starts in the pink-transparent theme, and fish greets you with
fastfetch.

## 6. Updating

- Widget: in your flake, `nix flake update plasma-terminal-widget`, then rebuild.
- Dotfiles/widgets: `git pull` here, re-run the two scripts.

## Troubleshooting

- **Terminal not transparent:** you are in a session started before the
  scheme/opacity change. New tab or restart the terminal. For widgets,
  check *Configure → Appearance → Terminal opacity* is < 1.
- **Icons show as boxes:** install a Nerd Font (above) and restart the
  terminal so it picks the font up.
- **Widget says it could not start the shell:** the configured program
  path doesn't exist (classic NixOS `/bin/bash` trap) — use
  `/run/current-system/sw/bin/bash`.
- **sudoedit opens nano instead of nvim:** the startup command sets
  `VISUAL`/`EDITOR`, check the shell in the widget actually has them in
  its environment (`VISUAL=nvim EDITOR=nvim sudoedit …` as written).
