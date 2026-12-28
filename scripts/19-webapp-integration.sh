#!/usr/bin/env bash
# HellsKitchen OS — Phase 19B.2 Native Brave PWA Identity & Dock Integration
# Discovers genuine Brave-generated '--app-id=' PWA launchers dynamically (ZERO invented IDs!).
# Migrates shortcuts (Super+Shift+W/G), pinned Dock favorites (in-place!), and Communication folder.
#
# Safety & Scope:
#   - Default: read-only dry-run preview. Explicit --apply required. NEVER runs as root/sudo.
#   - Preserves --profile-directory, login sessions, unrelated favorites, shortcuts & scaling.
#   - Does NOT hide/retire old hellskitchen-*.desktop launchers unless --retire-old is passed
#     (so you can verify the new native PWAs visually FIRST!).
#   - Never deletes old launchers. Never touches Brave profile data.
#
# Usage:
#   ./19-webapp-integration.sh [--dry-run | --apply] [--whatsapp] [--gemini] [--all]
#                              [--retire-old] [--keep-brave-icon]
set -euo pipefail

DO_APPLY=0
DO_WA=0
DO_GEM=0
ANY_APP=0
RETIRE_OLD=0
KEEP_BRAVE_ICON=0

for arg in "$@"; do
  case "${arg}" in
    --apply)           DO_APPLY=1 ;;
    --dry-run)         DO_APPLY=0 ;;
    --whatsapp)        DO_WA=1; ANY_APP=1 ;;
    --gemini)          DO_GEM=1; ANY_APP=1 ;;
    --all)             DO_WA=1; DO_GEM=1; ANY_APP=1 ;;
    --retire-old)      RETIRE_OLD=1 ;;
    --keep-brave-icon) KEEP_BRAVE_ICON=1 ;;
    -h|--help)         sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

[[ "${ANY_APP}" -eq 0 ]] && { DO_WA=1; DO_GEM=1; }

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "[PREVIEW/DRY-RUN] Zero changes will be made. Pass --apply after inspecting output."
fi

if [[ "${DO_APPLY}" -eq 1 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside your active GNOME Wayland session." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/phase19b2-${STAMP}"

DO_APPLY="${DO_APPLY}" DO_WA="${DO_WA}" DO_GEM="${DO_GEM}" \
RETIRE_OLD="${RETIRE_OLD}" KEEP_BRAVE_ICON="${KEEP_BRAVE_ICON}" \
BACKUP_ROOT="${BACKUP_ROOT}" BACKUP_DIR="${BACKUP_DIR}" \
python3 - <<'PY'
import ast, glob, json, os, re, shutil, subprocess, sys

do_apply = os.environ["DO_APPLY"] == "1"
do_wa = os.environ["DO_WA"] == "1"
do_gem = os.environ["DO_GEM"] == "1"
retire_old = os.environ["RETIRE_OLD"] == "1"
keep_brave_icon = os.environ["KEEP_BRAVE_ICON"] == "1"
backup_root = os.environ["BACKUP_ROOT"]
backup_dir = os.environ["BACKUP_DIR"]
app_dir = os.path.expanduser("~/.local/share/applications")
icon_base = os.path.expanduser("~/.local/share/icons/hicolor")
has_dbus = bool(os.environ.get("DBUS_SESSION_BUS_ADDRESS"))

def parse_desktop(path):
    kv = {}
    in_main = False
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
    return kv

def set_desktop_key(path, key, value):
    lines = open(path, encoding="utf-8").read().splitlines(True)
    out, in_main, done = [], False, False
    for line in lines:
        s = line.strip()
        if s == "[Desktop Entry]":
            in_main = True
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

def gs_get(sc, k):
    return subprocess.check_output(["gsettings", "get", sc, k], text=True, stderr=subprocess.DEVNULL).strip()

def gs_set(sc, k, v):
    subprocess.check_call(["gsettings", "set", sc, k, v])

def pl(v):
    return [] if not v or v.startswith("@as") else list(ast.literal_eval(v))

def fmt_list(items):
    return "[]" if not items else "[" + ", ".join("'" + x.replace("'", "\\'") + "'" for x in items) + "]"

def find_pwa(keyword):
    matches = []
    if not os.path.isdir(app_dir):
        return matches
    for p in sorted(glob.glob(f"{app_dir}/*.desktop")):
        bid = os.path.basename(p)
        if bid.startswith("hellskitchen-"):
            continue
        kv = parse_desktop(p)
        ex = kv.get("Exec", "")
        if "--app-id=" not in ex:
            continue
        name = kv.get("Name", "")
        if keyword in name.lower():
            m = re.search(r"--app-id=([a-z0-9]+)", ex, re.I)
            matches.append((bid, p, kv, m.group(1) if m else ""))
    return matches

def has_managed_icon(icon_id):
    for ext in ("svg", "png"):
        for sub in ("scalable", "256x256"):
            if os.path.isfile(os.path.join(icon_base, sub, "apps", f"{icon_id}.{ext}")):
                return True
    return False

targets = []
if do_wa:
    targets.append(("whatsapp", "WhatsApp", "hellskitchen-whatsapp.desktop", "hellskitchen-whatsapp", "Super+Shift+W", "Communication"))
if do_gem:
    targets.append(("gemini", "Gemini", "hellskitchen-gemini.desktop", "hellskitchen-gemini", "Super+Shift+G", None))

any_found = False
for slug, label, old_id, icon_id, hotkey, folder_id in targets:
    print(f"\n=== {label} Native Brave PWA Integration ===")
    matches = find_pwa(slug)
    if not matches:
        print(f"  [NOT INSTALLED] No Brave-generated '--app-id=' launcher found matching '{label}'.")
        print(f"  Manual step in Brave:")
        url = "https://web.whatsapp.com/" if slug == "whatsapp" else "https://gemini.google.com/"
        print(f"    1. Open {url} in Brave (keep your existing logged-in profile).")
        print("    2. Brave Menu (≡) -> Cast, save, and share -> Install page as app...")
        print("    3. Confirm Install, then re-run this script!")
        continue
    if len(matches) > 1:
        print(f"  [SKIP] Multiple Brave PWAs matched '{label}': {[m[0] for m in matches]} — resolve manually.")
        continue

    any_found = True
    new_id, new_path, kv, app_id = matches[0]
    raw_exec = kv.get("Exec", "")
    # Strip desktop field codes (%U, %F, etc.) for clean shortcut Exec
    clean_cmd = re.sub(r"\s+%[fFuUdDnNickvm]\b", "", raw_exec).strip()
    wm_class = kv.get("StartupWMClass", "<unset>")
    old_path = os.path.join(app_dir, old_id)
    sc_key = f"org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/{icon_id}/"

    print(f"  Discovered PWA   : {new_id}")
    print(f"  App ID           : {app_id}")
    print(f"  StartupWMClass   : {wm_class}")
    print(f"  Clean Shortcut   : {clean_cmd}")
    print(f"  Icon plan        : {'keep Brave icon' if keep_brave_icon or not has_managed_icon(icon_id) else f'set Icon={icon_id}'}")
    print(f"  Retire old?      : {'YES (NoDisplay=true, backed up)' if (retire_old and os.path.isfile(old_path)) else 'NO (preserved until visually verified!)'}")

    if not do_apply:
        if has_dbus:
            favs = pl(gs_get("org.gnome.shell", "favorite-apps"))
            if old_id in favs:
                print(f"  [DRY-RUN] Replace Dock favorite '{old_id}' -> '{new_id}' (same slot)")
            if folder_id:
                fsc = f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{folder_id}/"
                fapps = pl(gs_get(fsc, "apps"))
                if old_id in fapps:
                    print(f"  [DRY-RUN] Replace folder '{folder_id}' entry '{old_id}' -> '{new_id}'")
            print(f"  [DRY-RUN] Update {hotkey} command -> {clean_cmd}")
        continue

    ptr = os.path.join(backup_root, f"phase19b2-{slug}-latest.path")
    if not os.path.isfile(ptr):
        os.makedirs(backup_dir, exist_ok=True)
        shutil.copy2(new_path, os.path.join(backup_dir, new_id))
        if os.path.isfile(old_path):
            shutil.copy2(old_path, os.path.join(backup_dir, old_id))
        snap = {
            "slug": slug,
            "new_id": new_id,
            "old_id": old_id,
            "shortcut_schema": sc_key,
            "shortcut_cmd": gs_get(sc_key, "command") if has_dbus else None,
            "favorite_apps": pl(gs_get("org.gnome.shell", "favorite-apps")) if has_dbus else None,
            "folder_id": folder_id,
            "folder_apps": pl(gs_get(f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{folder_id}/", "apps")) if (has_dbus and folder_id) else None,
            "retired_old": False,
        }
        snap_path = os.path.join(backup_dir, f"{slug}-state.json")
        with open(snap_path, "w", encoding="utf-8") as fh:
            json.dump(snap, fh, indent=2)
        with open(ptr, "w", encoding="utf-8") as fh:
            fh.write(backup_dir + "\n")
        print(f"  Saved backup: {backup_dir}")

    # 1. Optional verified XDG icon update on generated PWA launcher
    if not keep_brave_icon and has_managed_icon(icon_id):
        set_desktop_key(new_path, "Icon", icon_id)
        print(f"  [APPLIED] Icon={icon_id} on {new_id}")

    # 2. Validate generated desktop entry
    if shutil.which("desktop-file-validate"):
        r = subprocess.run(["desktop-file-validate", new_path], text=True, capture_output=True)
        if r.returncode != 0:
            print(f"  [WARN] desktop-file-validate warnings on {new_id}: {r.stdout.strip()}")

    # 3. Migrate keyboard shortcut (only if custom shortcut exists)
    if has_dbus:
        customs = gs_get("org.gnome.settings-daemon.plugins.media-keys", "custom-keybindings")
        if f"/{icon_id}/" in customs:
            gs_set(sc_key, "command", clean_cmd)
            print(f"  [APPLIED] {hotkey} -> {clean_cmd}")
        else:
            print(f"  [INFO] Custom shortcut '{icon_id}' not registered — skipped shortcut migration.")

        # 4. Replace Dock favorite in-place (ONLY if already pinned!)
        favs = pl(gs_get("org.gnome.shell", "favorite-apps"))
        if old_id in favs:
            new_favs = []
            for x in favs:
                rep = new_id if x == old_id else x
                if rep not in new_favs:
                    new_favs.append(rep)
            gs_set("org.gnome.shell", "favorite-apps", fmt_list(new_favs))
            print(f"  [APPLIED] Dock favorite replaced in-place: {old_id} -> {new_id}")

        # 5. Replace Communication folder membership (preserving folder!)
        if folder_id:
            fsc = f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{folder_id}/"
            fapps = pl(gs_get(fsc, "apps"))
            if old_id in fapps:
                new_fapps = []
                for x in fapps:
                    rep = new_id if x == old_id else x
                    if rep not in new_fapps:
                        new_fapps.append(rep)
                gs_set(fsc, "apps", fmt_list(new_fapps))
                print(f"  [APPLIED] Folder '{folder_id}' updated: {old_id} -> {new_id}")

    # 6. Retire old launcher ONLY on explicit --retire-old (sets NoDisplay=true, never deletes!)
    if retire_old and os.path.isfile(old_path):
        set_desktop_key(old_path, "NoDisplay", "true")
        print(f"  [RETIRED] Set NoDisplay=true on {old_id} (file preserved, backed up)")
        if os.path.isfile(ptr):
            bdir = open(ptr).read().strip()
            sp = os.path.join(bdir, f"{slug}-state.json")
            if os.path.isfile(sp):
                d = json.load(open(sp))
                d["retired_old"] = True
                json.dump(d, open(sp, "w"), indent=2)

if do_apply and any_found and shutil.which("update-desktop-database"):
    subprocess.run(["update-desktop-database", app_dir], check=False)
    print("\n[PASS] Refreshed user desktop database.")

if any_found:
    print("\nIMPORTANT: Do NOT claim independent Dock grouping until you launch the app and confirm")
    print("its running window gets its own icon (or check Alt+F2 -> 'lg' -> Windows tab).")
PY
