#!/usr/bin/env bash
# HellsKitchen OS — Native Brave PWA Integration for YouTube & Facebook
# Mirrors Phase 19B.2 (WhatsApp & Gemini):
#   - Keeps Brave as the DEFAULT browser (never changes xdg-settings default-web-browser!).
#   - Uses genuine Brave-generated '--app-id=' PWA launchers (independent Dock icon on Wayland!).
#   - Uses latest official Facebook #0866FF circular SVG (assets/icons/hellskitchen-facebook.svg)
#     and local Papirus YouTube SVG (youtube.svg #fa2235).
#   - Refuses to create broken '--app=https://' URL hacks that group under Brave on Wayland.
#   - Default: read-only preview. Explicit --apply required. NEVER runs as root/sudo.
#
# Usage:
#   ./scripts/19b-social-webapps.sh [--dry-run | --apply] [--youtube] [--facebook] [--all]
#                                   [--pin-dock] [--keep-brave-icon] [--rollback]
set -euo pipefail

DO_APPLY=0
DO_YT=0
DO_FB=0
ANY_APP=0
PIN_DOCK=0
KEEP_BRAVE_ICON=0
DO_ROLLBACK=0

for arg in "$@"; do
  case "${arg}" in
    --apply)           DO_APPLY=1 ;;
    --dry-run)         DO_APPLY=0 ;;
    --youtube)         DO_YT=1; ANY_APP=1 ;;
    --facebook)        DO_FB=1; ANY_APP=1 ;;
    --all)             DO_YT=1; DO_FB=1; ANY_APP=1 ;;
    --pin-dock)        PIN_DOCK=1 ;;
    --keep-brave-icon) KEEP_BRAVE_ICON=1 ;;
    --rollback)        DO_ROLLBACK=1 ;;
    -h|--help)         sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

[[ "${ANY_APP}" -eq 0 ]] && { DO_YT=1; DO_FB=1; }

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
APP_DIR="${HOME}/.local/share/applications"
ICON_BASE="${HOME}/.local/share/icons/hicolor"
SCALABLE_DIR="${ICON_BASE}/scalable/apps"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/phase19b-social-${STAMP}"
PTR="${BACKUP_ROOT}/phase19b-social-latest.path"

# Rollback mode
if [[ "${DO_ROLLBACK}" -eq 1 ]]; then
  if [[ ! -f "${PTR}" ]]; then
    echo "[INFO] No social web-app backup pointer found — nothing to roll back."
    exit 0
  fi
  BD="$(cat "${PTR}")"
  if [[ -f "${BD}/state.json" ]]; then
    python3 - "${BD}" "${APP_DIR}" "${SCALABLE_DIR}" <<'PY'
import ast, json, os, shutil, subprocess, sys
bd, app_dir, sc_dir = sys.argv[1], sys.argv[2], sys.argv[3]
st = json.load(open(os.path.join(bd, "state.json")))
for fname in st.get("backed_up_launchers", []):
    src = os.path.join(bd, fname)
    if os.path.isfile(src):
        shutil.copy2(src, os.path.join(app_dir, fname))
        print(f"[RESTORED] {app_dir}/{fname}")
for icon_fn in st.get("installed_icons", []):
    p = os.path.join(sc_dir, icon_fn)
    if os.path.isfile(p):
        os.remove(p)
        print(f"[REMOVED] {p}")
if os.environ.get("DBUS_SESSION_BUS_ADDRESS") and st.get("pinned_ids"):
    raw = subprocess.check_output(["gsettings", "get", "org.gnome.shell", "favorite-apps"], text=True).strip()
    favs = [] if raw.startswith("@as") else list(ast.literal_eval(raw))
    kept = [x for x in favs if x not in st["pinned_ids"]]
    if kept != favs:
        fmt = "[]" if not kept else "[" + ", ".join("'" + x + "'" for x in kept) + "]"
        subprocess.check_call(["gsettings", "set", "org.gnome.shell", "favorite-apps", fmt])
        print(f"[RESTORED] Removed pinned social PWA(s) from Dock: {st['pinned_ids']}")
PY
    command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${APP_DIR}" 2>/dev/null || true
    command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -f -t "${ICON_BASE}" >/dev/null 2>&1 || true
  fi
  rm -f "${PTR}"
  echo "Rollback complete. Brave default browser untouched."
  exit 0
fi

# Read-only default browser confirmation (NEVER modifies!)
DEF_BROWSER="$(xdg-settings get default-web-browser 2>/dev/null || echo 'unknown')"
echo "Default browser (UNTOUCHED): ${DEF_BROWSER}"
[[ "${DO_APPLY}" -eq 0 ]] && echo "[PREVIEW/DRY-RUN] Zero changes will be made. Pass --apply after installing PWAs in Brave."

DO_APPLY="${DO_APPLY}" DO_YT="${DO_YT}" DO_FB="${DO_FB}" \
PIN_DOCK="${PIN_DOCK}" KEEP_BRAVE_ICON="${KEEP_BRAVE_ICON}" \
BACKUP_DIR="${BACKUP_DIR}" PTR="${PTR}" \
python3 - <<'PY'
import ast, glob, json, os, re, shutil, subprocess

do_apply = os.environ["DO_APPLY"] == "1"
do_yt = os.environ["DO_YT"] == "1"
do_fb = os.environ["DO_FB"] == "1"
pin_dock = os.environ["PIN_DOCK"] == "1"
keep_brave_icon = os.environ["KEEP_BRAVE_ICON"] == "1"
backup_dir = os.environ["BACKUP_DIR"]
ptr = os.environ["PTR"]

app_dir = os.path.expanduser("~/.local/share/applications")
sc_dir = os.path.expanduser("~/.local/share/icons/hicolor/scalable/apps")
has_dbus = bool(os.environ.get("DBUS_SESSION_BUS_ADDRESS"))

def parse_desktop(path):
    kv = {}; in_main = False
    with open(path, encoding="utf-8", errors="replace") as fh:
        for line in fh:
            s = line.strip()
            if s == "[Desktop Entry]": in_main = True; continue
            if s.startswith("[") and s != "[Desktop Entry]": in_main = False; continue
            if in_main and "=" in s and not s.startswith("#"):
                k, v = s.split("=", 1); kv.setdefault(k, v)
    return kv

def set_desktop_key(path, key, value):
    lines = open(path, encoding="utf-8").read().splitlines(True)
    out, in_main, done = [], False, False
    for line in lines:
        s = line.strip()
        if s == "[Desktop Entry]": in_main = True
        elif s.startswith("[") and s != "[Desktop Entry]":
            if in_main and not done:
                out.append(f"{key}={value}\n"); done = True
            in_main = False
        if in_main and line.startswith(f"{key}="):
            out.append(f"{key}={value}\n"); done = True; continue
        out.append(line)
    if in_main and not done:
        out.append(f"{key}={value}\n")
    open(path, "w", encoding="utf-8").writelines(out)

def find_pwa(keyword):
    matches = []
    if not os.path.isdir(app_dir):
        return matches
    for p in sorted(glob.glob(f"{app_dir}/*.desktop")):
        bid = os.path.basename(p)
        kv = parse_desktop(p)
        if "--app-id=" not in kv.get("Exec", ""):
            continue
        if keyword in kv.get("Name", "").lower():
            m = re.search(r"--app-id=([a-z0-9]+)", kv.get("Exec", ""), re.I)
            matches.append((bid, p, kv, m.group(1) if m else ""))
    return matches

targets = []
fb_latest_svg = "/home/mahdi/Ubuntu-Setup/assets/icons/hellskitchen-facebook.svg"
fb_icon_src = fb_latest_svg if os.path.isfile(fb_latest_svg) else "/usr/share/icons/Papirus/64x64/apps/facebook.svg"
if do_yt:
    targets.append(("youtube", "YouTube", "https://www.youtube.com/", "hellskitchen-youtube", "/usr/share/icons/Papirus/64x64/apps/youtube.svg"))
if do_fb:
    targets.append(("facebook", "Facebook", "https://www.facebook.com/", "hellskitchen-facebook", fb_icon_src))

state = {"backed_up_launchers": [], "installed_icons": [], "pinned_ids": []}
any_found = False

for slug, label, url, icon_id, icon_src in targets:
    print(f"\n=== {label} Native Brave PWA ===")
    matches = find_pwa(slug)
    if not matches:
        print(f"  [NOT INSTALLED YET] No Brave-generated '--app-id=' launcher found for '{label}'.")
        print(f"  Install natively in Brave (keeps Brave as default & reuses your login):")
        print(f"    1. Open {url} in Brave")
        print(f"    2. Menu (≡) -> Cast, save, and share -> Install page as app... -> Install")
        print(f"    3. Re-run: /home/mahdi/Ubuntu-Setup/scripts/19b-social-webapps.sh --apply --{slug} --pin-dock")
        continue
    if len(matches) > 1:
        print(f"  [SKIP] Multiple Brave PWAs matched '{label}': {[m[0] for m in matches]} — resolve manually.")
        continue

    any_found = True
    bid, path, kv, app_id = matches[0]
    wm = kv.get("StartupWMClass", "<unset>")
    print(f"  Discovered PWA : {bid}")
    print(f"  App ID         : {app_id}")
    print(f"  StartupWMClass : {wm}")
    print(f"  Icon source    : {'keep Brave icon' if keep_brave_icon else icon_src}")
    print(f"  Pin to Dock?   : {'YES (append to end, existing order preserved)' if pin_dock else 'NO (pass --pin-dock to pin)'}")

    if not do_apply:
        continue

    if not os.path.isfile(ptr):
        os.makedirs(backup_dir, exist_ok=True)
        with open(ptr, "w", encoding="utf-8") as fh:
            fh.write(backup_dir + "\n")
    else:
        backup_dir = open(ptr).read().strip()
        sp = os.path.join(backup_dir, "state.json")
        if os.path.isfile(sp):
            state = json.load(open(sp))

    # Backup original .desktop once
    bak_dest = os.path.join(backup_dir, bid)
    if not os.path.exists(bak_dest):
        shutil.copy2(path, bak_dest)
        if bid not in state["backed_up_launchers"]:
            state["backed_up_launchers"].append(bid)

    # Install verified local Papirus SVG icon & update ONLY Icon=
    if not keep_brave_icon and os.path.isfile(icon_src):
        os.makedirs(sc_dir, exist_ok=True)
        icon_fn = f"{icon_id}.svg"
        dst_icon = os.path.join(sc_dir, icon_fn)
        shutil.copy2(icon_src, dst_icon)
        os.chmod(dst_icon, 0o644)
        if icon_fn not in state["installed_icons"]:
            state["installed_icons"].append(icon_fn)
        set_desktop_key(path, "Icon", icon_id)
        print(f"  [APPLIED] Installed {dst_icon} & set Icon={icon_id} in {bid}")

    if shutil.which("desktop-file-validate"):
        r = subprocess.run(["desktop-file-validate", path], text=True, capture_output=True)
        if r.returncode != 0:
            print(f"  [WARN] desktop-file-validate: {r.stdout.strip()}")
        else:
            print(f"  [PASS] desktop-file-validate: {bid}")

    # Optional Dock pin (appends to end — never reorders existing favorites!)
    if pin_dock and has_dbus:
        raw = subprocess.check_output(["gsettings", "get", "org.gnome.shell", "favorite-apps"], text=True).strip()
        favs = [] if raw.startswith("@as") else list(ast.literal_eval(raw))
        if bid in favs:
            print(f"  [OK] Already pinned in Dock: {bid}")
        else:
            favs.append(bid)
            fmt = "[" + ", ".join("'" + x + "'" for x in favs) + "]"
            subprocess.check_call(["gsettings", "set", "org.gnome.shell", "favorite-apps", fmt])
            if bid not in state["pinned_ids"]:
                state["pinned_ids"].append(bid)
            print(f"  [APPLIED] Pinned to end of Dock: {bid}")

    json.dump(state, open(os.path.join(backup_dir, "state.json"), "w"), indent=2)

if do_apply and any_found:
    if shutil.which("update-desktop-database"):
        subprocess.run(["update-desktop-database", app_dir], check=False)
    icon_base = os.path.expanduser("~/.local/share/icons/hicolor")
    if shutil.which("gtk-update-icon-cache") and os.path.isfile("/usr/share/icons/hicolor/index.theme"):
        shutil.copy2("/usr/share/icons/hicolor/index.theme", os.path.join(icon_base, "index.theme"))
        subprocess.run(["gtk-update-icon-cache", "-f", "-t", icon_base], check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print("\nCaches refreshed. Launch YouTube/Facebook and confirm separate Dock icons visually!")
    print("If either still groups under Brave on Wayland: Alt+F2 -> 'lg' -> Windows tab to check wm_class.")
PY
