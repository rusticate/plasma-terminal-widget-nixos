#!/usr/bin/env bash
# Install the dotfiles in dotfiles/ into $HOME:
#   fastfetch config + logo, Konsole BreezeTransparent scheme (+ profile
#   assignment), Neovim pinkish theme, OpenCode pink-transparent theme.
#
# Existing files are backed up next to themselves as <file>.bak.<timestamp>
# before being overwritten. cli.json is merged (theme key only), never
# overwritten wholesale. See SETUP.md for the full NixOS setup.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
ts="$(date +%Y%m%d%H%M%S)"

backup_and_copy() {
    local src="$1" dest="$2"
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ]; then
        cp -a "$dest" "$dest.bak.$ts"
        echo "backup: $dest.bak.$ts"
    fi
    cp "$src" "$dest"
    echo "installed: $dest"
}

backup_and_copy "$repo/dotfiles/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
backup_and_copy "$repo/dotfiles/fastfetch/logo.txt" "$HOME/.config/fastfetch/logo.txt"
backup_and_copy "$repo/dotfiles/konsole/BreezeTransparent.colorscheme" "$HOME/.local/share/konsole/BreezeTransparent.colorscheme"
backup_and_copy "$repo/dotfiles/nvim/init.lua" "$HOME/.config/nvim/init.lua"
backup_and_copy "$repo/dotfiles/nvim/colors/pinkish.vim" "$HOME/.config/nvim/colors/pinkish.vim"
backup_and_copy "$repo/dotfiles/opencode/themes/pink-transparent.json" "$HOME/.config/opencode/themes/pink-transparent.json"

# --- OpenCode CLI config: merge only the theme selection -----------------
python3 - <<'PY'
import json, os
path = os.path.expanduser("~/.config/opencode/cli.json")
os.makedirs(os.path.dirname(path), exist_ok=True)
cfg = {}
if os.path.exists(path):
    with open(path) as f:
        cfg = json.load(f)
    with open(path + ".bak.pre-pink-theme", "w") as f:
        json.dump(cfg, f, indent=2)
cfg.setdefault("$schema", "https://opencode.ai/v2/cli.json")
cfg["theme"] = {"name": "pink-transparent", "mode": "dark"}
with open(path, "w") as f:
    json.dump(cfg, f, indent=2)
    f.write("\n")
print("merged theme into:", path)
PY

# --- Konsole: point the default profile at BreezeTransparent -------------
# Transparent backgrounds only apply to sessions started after this.
if command -v python3 >/dev/null 2>&1; then
    python3 - <<'PY'
import configparser, glob, os, re, shutil, time

data_home = os.path.expanduser("~/.local/share/konsole")
cfg_home = os.path.expanduser("~/.config")

# Default profile from konsolerc, else the first *.profile found.
profile = None
konsolerc = os.path.join(cfg_home, "konsolerc")
if os.path.exists(konsolerc):
    text = open(konsolerc).read()
    m = re.search(r"DefaultProfile=(.+)", text)
    if m:
        name = m.group(1).strip()
        if not name.endswith(".profile"):
            name += ".profile"
        cand = os.path.join(data_home, name)
        if os.path.exists(cand):
            profile = cand
if profile is None:
    profiles = sorted(glob.glob(os.path.join(data_home, "*.profile")))
    profiles = [p for p in profiles if ".bak" not in p]
    profile = profiles[0] if profiles else None

if profile is None:
    print("konsole: no profile found, skipping scheme assignment "
          "(create one in Konsole, or set Appearance > ColorScheme manually)")
else:
    shutil.copy2(profile, profile + ".bak.pre-transparent." + str(int(time.time())))
    cp = configparser.ConfigParser()
    cp.optionxform = str
    cp.read(profile)
    if not cp.has_section("Appearance"):
        cp.add_section("Appearance")
    cp.set("Appearance", "ColorScheme", "BreezeTransparent")
    # Enum::ScrollBarHidden - Konsole's scrollbar enum is Left=0, Right=1, Hidden=2.
    cp.set("Appearance", "ScrollBarPosition", "2")
    with open(profile, "w") as f:
        cp.write(f)
    print("konsole: set ColorScheme=BreezeTransparent and hid the scrollbar in", profile)
PY
else
    echo "python3 not found: set ColorScheme=BreezeTransparent under [Appearance]" >&2
    echo "in your Konsole profile manually (see SETUP.md)." >&2
fi

# --- Konsole: hide menubar and toolbars ----------------------------------
# Konsole has no persistent setting for these; its own CLI flags do the job
# for anything launched through its desktop entry. Override the entry with
# a copy whose Exec lines add them (Ctrl+Shift+M / the View menu still work).
# The tab bar is deliberately kept: tabs stay usable and visible.
desktop=""
for d in /run/current-system/sw/share/applications /usr/share/applications; do
    if [ -f "$d/org.kde.konsole.desktop" ]; then
        desktop="$d/org.kde.konsole.desktop"
        break
    fi
done
if [ -n "$desktop" ]; then
    mkdir -p "$HOME/.local/share/applications"
    python3 - "$desktop" <<'PY'
import os, re, sys
src = open(sys.argv[1]).read()
src = re.sub(r'^Exec=konsole(?!\s+--hide-menubar)',
             'Exec=konsole --hide-menubar --hide-toolbars',
             src, flags=re.M)
dest = os.path.expanduser('~/.local/share/applications/org.kde.konsole.desktop')
open(dest, 'w').write(src)
print('konsole: hid menubar/toolbars/tabbar via', dest)
PY
else
    echo "konsole: desktop entry not found; skipping UI-chrome override" >&2
fi

echo
echo "Done. Restart Konsole and OpenCode (or open new tabs) for the themes to apply."
echo "Widget setup (editor + fastfetch terminals) is separate: see SETUP.md,"
echo "or run scripts/setup-widgets.py (agentic plasmashell restart required)."
