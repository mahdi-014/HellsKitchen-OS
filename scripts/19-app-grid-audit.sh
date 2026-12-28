#!/usr/bin/env bash
# HellsKitchen OS — Phase 19B Read-Only Application Grid & Icon Audit
# Zero sudo. Zero modifications. Saves report under /home/mahdi/Ubuntu-Setup/logs/.
set -uo pipefail

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
LOG_DIR="${REPO_ROOT}/logs"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase19b-app-audit-${STAMP}.txt"
mkdir -p "${LOG_DIR}"

python3 - <<'PY' | tee "${OUT}"
import ast, glob, os, subprocess

dirs = [
    os.path.expanduser("~/.local/share/applications"),
    "/usr/share/applications",
    "/var/lib/snapd/desktop/applications",
]

def parse_desktop(path):
    kv = {}
    in_main = False
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            for line in fh:
                s = line.strip()
                if s == "[Desktop Entry]":
                    in_main = True; continue
                if s.startswith("[") and s != "[Desktop Entry]":
                    in_main = False; continue
                if in_main and "=" in s and not s.startswith("#"):
                    k, v = s.split("=", 1)
                    kv.setdefault(k, v)
    except OSError:
        return None
    return kv

def gget(sc, k):
    if not os.environ.get("DBUS_SESSION_BUS_ADDRESS"):
        return None
    try:
        return subprocess.check_output(["gsettings", "get", sc, k], text=True, stderr=subprocess.DEVNULL).strip()
    except Exception:
        return None

def parse_list(val):
    if not val or val.startswith("@as"):
        return []
    try:
        v = ast.literal_eval(val)
        return [str(x) for x in v] if isinstance(v, list) else []
    except Exception:
        return []

print("============================================================")
print("HellsKitchen OS — Phase 19B Application Grid & Icon Audit")
print("============================================================")
has_dbus = bool(os.environ.get("DBUS_SESSION_BUS_ADDRESS"))
print(f"DBUS_SESSION: {'present' if has_dbus else 'UNSET (live folder/favorite checks skipped)'}")

favs = parse_list(gget("org.gnome.shell", "favorite-apps")) if has_dbus else []
folders = parse_list(gget("org.gnome.desktop.app-folders", "folder-children")) if has_dbus else []
folder_members = {}
for fid in folders:
    sc = f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{fid}/"
    folder_members[fid] = {
        "name": gget(sc, "name"),
        "apps": parse_list(gget(sc, "apps")),
    }

print(f"\n=== 1. Current Dock Favorites ({len(favs)}) ===")
for f in favs:
    print(f"  - {f}")

print(f"\n=== 2. Existing GNOME App Folders ({len(folders)}) ===")
if not folders:
    print("  (none)")
for fid, info in folder_members.items():
    print(f"  [{fid}] name={info['name']} apps={len(info['apps'])}: {info['apps']}")

picker = gget("org.gnome.shell", "app-picker-layout") if has_dbus else None
print(f"\n=== 3. Existing app-picker-layout ===")
print(f"  {picker if picker else '(unavailable without D-Bus)'}")

print("\n=== 4. Desktop Entry Scan (All 3 Standard Locations) ===")
seen_by_id = {}
dups_by_name = {}
missing_icons = []
broken_execs = []
visible = []

for d in dirs:
    if not os.path.isdir(d):
        continue
    for path in sorted(glob.glob(f"{d}/*.desktop")):
        bid = os.path.basename(path)
        if bid in seen_by_id:
            continue  # higher-priority XDG dir shadows lower
        kv = parse_desktop(path)
        if not kv or kv.get("Type") != "Application":
            continue
        seen_by_id[bid] = (path, kv)
        nd = kv.get("NoDisplay", "").lower() == "true"
        hd = kv.get("Hidden", "").lower() == "true"
        only = kv.get("OnlyShowIn", "")
        only_ok = (not only) or any(x in only for x in ("GNOME", "ubuntu"))
        if nd or hd or not only_ok:
            continue
        name = kv.get("Name", bid)
        icon = kv.get("Icon", "")
        exec_tok = kv.get("Exec", "").split(" ")[0].strip('"')
        cats = kv.get("Categories", "")
        visible.append((bid, name, icon, cats, path))
        dups_by_name.setdefault(name.lower(), []).append(bid)
        if icon.startswith("/") and not os.path.exists(icon):
            missing_icons.append((bid, icon))
        if exec_tok and exec_tok.startswith("/") and not os.path.exists(exec_tok):
            broken_execs.append((bid, exec_tok))

print(f"Total visible applications: {len(visible)}")
for bid, name, icon, cats, path in sorted(visible, key=lambda x: x[1].lower()):
    pin = " [DOCK]" if bid in favs else ""
    in_f = [fid for fid, info in folder_members.items() if bid in info["apps"]]
    ftag = f" [folder:{','.join(in_f)}]" if in_f else ""
    print(f"  {bid:54s} | {name:28s} | icon={icon}{pin}{ftag}")

print("\n=== 5. Duplicates, Missing Absolute Icons & Broken Absolute Execs ===")
dups = {k: v for k, v in dups_by_name.items() if len(v) > 1}
print(f"  Duplicate visible names : {dups if dups else 'none'}")
print(f"  Missing absolute icons  : {missing_icons if missing_icons else 'none'}")
print(f"  Broken absolute Execs   : {broken_execs if broken_execs else 'none'}")

print("\n=== 6. WhatsApp & Gemini Launchers ===")
for target in ("hellskitchen-whatsapp.desktop", "hellskitchen-gemini.desktop"):
    p = os.path.expanduser(f"~/.local/share/applications/{target}")
    if os.path.isfile(p):
        kv = parse_desktop(p) or {}
        print(f"  {target}:")
        for k in ("Name", "Exec", "Icon", "StartupWMClass", "Categories"):
            print(f"    {k} = {kv.get(k, '<unset>')}")
    else:
        print(f"  {target}: (absent in this context)")

print("\n=== 7. Read-Only Status ===")
print("Zero settings or files were modified.")
PY
