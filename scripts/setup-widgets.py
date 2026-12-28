#!/usr/bin/env python3
"""Configure two Plasma Terminal widgets on the desktop containment:

1. "NixOS Config" editor widget: bash in /etc/nixos, translucent,
   startup runs nvim on /etc/nixos/configuration.nix via sudoedit.
2. "Fastfetch" widget: bash, translucent, startup runs fastfetch.

Existing Terminal widget instances on the desktop are reused and
reconfigured; missing ones are added. By default this stops
plasmashell, edits appletsrc (with a backup), and restarts plasmashell.
Use --dry-run to preview the diff, --no-restart to edit in place
without touching the service (edits then only apply on next start,
and a running plasmashell may overwrite them on exit), or
--write-to PATH to write the result elsewhere (testing).
"""
import argparse
import difflib
import os
import re
import shutil
import subprocess
import sys
import time

PLUGIN = "io.github.cir0cuit.plasmaterminal"
SERVICE = "plasma-plasmashell.service"


def parse_sections(text):
    """Return ordered list of [name, [(key, value), ...]] preserving order."""
    sections = []
    current = None
    for line in text.splitlines():
        m = re.match(r"^\[(.+)\]\s*$", line)
        if m:
            current = [m.group(1), []]
            sections.append(current)
        elif current is not None and "=" in line and not line.startswith((" ", "\t")):
            k, _, v = line.partition("=")
            current[1].append((k.strip(), v.strip()))
    return sections


def render(sections):
    out = []
    for name, entries in sections:
        out.append(f"[{name}]")
        for k, v in entries:
            out.append(f"{k}={v}")
        out.append("")
    return "\n".join(out)


def get_section(sections, name, create=False):
    for s in sections:
        if s[0] == name:
            return s
    if create:
        s = [name, []]
        sections.append(s)
        return s
    return None


def set_key(section, key, value):
    for i, (k, _) in enumerate(section[1]):
        if k == key:
            section[1][i] = (k, value)
            return
    section[1].append((key, value))


def find_desktop_containment(sections):
    candidates = []
    for name, entries in sections:
        if re.fullmatch(r"Containments\]\[\d+", name):
            d = dict(entries)
            if d.get("plugin") == "org.kde.plasma.folder":
                candidates.append((name, d))
    if not candidates:
        raise SystemExit("no desktop containment (org.kde.plasma.folder) found")
    for name, d in candidates:
        if d.get("lastScreen") == "0":
            return name
    return candidates[0][0]


def bash_path():
    for cand in ("/run/current-system/sw/bin/bash", shutil.which("bash"), "/bin/bash"):
        if cand and os.path.exists(cand):
            return cand
    return "bash"


def configure(sections, screen_w, screen_h, refresh=10):
    cont = find_desktop_containment(sections)  # e.g. Containments][717
    cid = cont.split("][")[1].rstrip("]")

    # Existing terminal applets on this containment, and max applet id.
    applets = []
    # IDs share one global counter (containments, applets, nested
    # sub-applets), so allocate above every ID anywhere in the file.
    max_id = 0
    for name, _entries in sections:
        for tok in re.findall(r"\[(?:Applets|Containments)\]\[(\d+)", name):
            max_id = max(max_id, int(tok))
    for name, entries in sections:
        m = re.fullmatch(rf"Containments\]\[{cid}\]\[Applets\]\[(\d+)", name)
        if m and dict(entries).get("plugin") == PLUGIN:
            applets.append(int(m.group(1)))
    applets.sort()

    def ensure_applet(aid):
        name = f"Containments][{cid}][Applets][{aid}"
        if get_section(sections, name) is None:
            get_section(sections, name, create=True)[1] = [
                ("immutability", "1"),
                ("plugin", PLUGIN),
            ]
        return aid

    editor_id = applets[0] if applets else ensure_applet(max_id + 1)
    if len(applets) >= 2:
        ff_id = applets[1]
    else:
        ff_id = ensure_applet(max_id + 1 if applets else max_id + 2)

    shell = bash_path()

    def cfg(aid, group, **kv):
        sec = get_section(
            sections, f"Containments][{cid}][Applets][{aid}][Configuration][{group}",
            create=True,
        )
        for k, v in kv.items():
            set_key(sec, k, v)

    def cfg_default(aid, group, key, value):
        """Set a key only when it is not set yet, so opacities tuned in the
        widget's settings dialog survive re-running this script."""
        sec = get_section(
            sections, f"Containments][{cid}][Applets][{aid}][Configuration][{group}",
            create=True,
        )
        existing = dict(sec[1]).get(key, "")
        if existing == "":
            set_key(sec, key, value)

    # 1. Editor widget
    cfg(editor_id, "Appearance",
        backgroundMode="1",
        fontFamily="JetBrainsMono Nerd Font Mono")
    cfg_default(editor_id, "Appearance", "terminalOpacity", "0.7")
    cfg(editor_id, "Shell",
        shellProgram=shell,
        startupCommand="VISUAL=nvim EDITOR=nvim sudoedit /etc/nixos/configuration.nix",
        workingDirectory="/etc/nixos")

    # 2. Fastfetch widget. With --refresh it re-runs fastfetch on a timer so
    # clock, uptime and memory stay live; 0 runs it once.
    cfg(ff_id, "Appearance",
        backgroundMode="1",
        fontFamily="JetBrainsMono Nerd Font Mono",
        fontSize="9")
    cfg_default(ff_id, "Appearance", "terminalOpacity", "0.75")
    ff_command = ("fastfetch" if refresh <= 0
                  else f"while true; do clear; fastfetch; sleep {refresh}; done")
    cfg(ff_id, "Shell",
        shellProgram=shell,
        startupCommand=ff_command)

    # Geometries: keep the editor where it is if it already existed;
    # place the fastfetch widget in a wide strip under it.
    cont_sec = get_section(sections, cont)
    ff_geom = (80, 612, 1152, 400)
    if screen_h < 1052:  # keep inside the screen above the panel
        ff_geom = (80, max(80, screen_h - 460), min(1152, screen_w - 160), 400)
    for key in ("ItemGeometries-1920x1080", "ItemGeometriesHorizontal"):
        entries = dict(cont_sec[1])
        raw = entries.get(key, "")
        geoms = {}
        order = []
        for part in raw.split(";"):
            part = part.strip()
            if not part:
                continue
            m = re.match(r"(Applet-\d+):(.+)", part)
            if m:
                geoms[m.group(1)] = m.group(2)
                order.append(m.group(1))
        ff_key = f"Applet-{ff_id}"
        if ff_key not in geoms:
            order.append(ff_key)
            geoms[ff_key] = ",".join(str(x) for x in ff_geom) + ",0"
        ed_key = f"Applet-{editor_id}"
        if ed_key not in geoms:
            order.append(ed_key)
            geoms[ed_key] = "80,80,1152,512,0"
        set_key(cont_sec, key, "".join(f"{k}:{geoms[k]};" for k in order))
    return editor_id, ff_id


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--appletsrc", default=os.path.expanduser(
        "~/.config/plasma-org.kde.plasma.desktop-appletsrc"))
    ap.add_argument("--screen", default="1920x1080",
                    help="desktop size WIDTHxHEIGHT for geometry clamping")
    ap.add_argument("--refresh", type=int, default=10, metavar="SECONDS",
                    help="re-run fastfetch every SECONDS in the fastfetch widget "
                         "(0 = run it once)")
    ap.add_argument("--dry-run", action="store_true", help="print diff, change nothing")
    ap.add_argument("--no-restart", action="store_true",
                    help="edit in place without restarting plasmashell")
    ap.add_argument("--write-to", help="write result to PATH instead of the appletsrc")
    args = ap.parse_args()

    screen_w, screen_h = (int(x) for x in args.screen.lower().split("x"))
    with open(args.appletsrc) as f:
        original = f.read()
    sections = parse_sections(original)
    editor_id, ff_id = configure(sections, screen_w, screen_h, args.refresh)
    result = render(sections)

    if args.dry_run:
        diff = difflib.unified_diff(
            original.splitlines(keepends=True), result.splitlines(keepends=True),
            fromfile=args.appletsrc, tofile="modified")
        sys.stdout.writelines(diff)
        print(f"# editor applet={editor_id} fastfetch applet={ff_id}", file=sys.stderr)
        return 0

    dest = args.write_to or args.appletsrc
    restart = not args.no_restart and not args.write_to
    backup = dest + ".bak." + str(int(time.time()))
    if not args.write_to and os.path.exists(dest):
        shutil.copy2(dest, backup)
        print(f"backup: {backup}")

    started = False
    try:
        if restart:
            subprocess.run(["systemctl", "--user", "stop", SERVICE], check=False)
            time.sleep(1)
            started = True
        with open(dest, "w") as f:
            f.write(result)
        print(f"wrote {dest} (editor={editor_id}, fastfetch={ff_id})")
    finally:
        if restart and started:
            subprocess.run(["systemctl", "--user", "start", SERVICE], check=False)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
