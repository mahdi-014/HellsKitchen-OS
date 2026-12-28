#!/usr/bin/env bash
# HellsKitchen OS — Phase 19B Native GNOME Application Folder Organization
# Uses supported GNOME 50 schemas ONLY:
#   org.gnome.desktop.app-folders
#   org.gnome.desktop.app-folders.folder
#   (NEVER unpins Dock favorites; NEVER resets unrelated existing folders or app-picker-layout!)
#
# Default: read-only preview. Explicit --apply required. NEVER runs as root/sudo.
# Skips any folder with < 2 visible (non-Dock-pinned) apps to avoid empty/1-app folders!
set -euo pipefail

DO_APPLY=0
for arg in "$@"; do
  case "${arg}" in
    --apply)   DO_APPLY=1 ;;
    --dry-run) DO_APPLY=0 ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "[PREVIEW/DRY-RUN] Zero changes will be made. Pass --apply to organize folders."
fi

if [[ "${DO_APPLY}" -eq 1 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside your active GNOME Wayland session." >&2
  exit 1
fi

# Verify installed schemas
for sc in org.gnome.desktop.app-folders org.gnome.desktop.app-folders.folder; do
  if ! gsettings list-keys "${sc}" >/dev/null 2>&1; then
    echo "ERROR: Required schema '${sc}' not found." >&2
    exit 1
  fi
done

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="${BACKUP_ROOT}/phase19b-folders-${STAMP}.json"
PTR="${BACKUP_ROOT}/phase19b-folders-latest.path"

DO_APPLY="${DO_APPLY}" BACKUP_FILE="${BACKUP_FILE}" BACKUP_ROOT="${BACKUP_ROOT}" PTR="${PTR}" python3 - <<'PY'
import ast, glob, json, os, subprocess, sys

do_apply = os.environ["DO_APPLY"] == "1"
backup_file = os.environ["BACKUP_FILE"]
backup_root = os.environ["BACKUP_ROOT"]
ptr_file = os.environ["PTR"]
has_dbus = bool(os.environ.get("DBUS_SESSION_BUS_ADDRESS"))

dirs = [
    os.path.expanduser("~/.local/share/applications"),
    "/usr/share/applications",
    "/var/lib/snapd/desktop/applications",
]

# Detect installed visible .desktop IDs dynamically
installed = set()
for d in dirs:
    if not os.path.isdir(d):
        continue
    for p in glob.glob(f"{d}/*.desktop"):
        bid = os.path.basename(p)
        kv = {}
        in_main = False
        try:
            with open(p, encoding="utf-8", errors="replace") as fh:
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
            continue
        if kv.get("Type") != "Application":
            continue
        if kv.get("NoDisplay", "").lower() == "true" or kv.get("Hidden", "").lower() == "true":
            continue
        only = kv.get("OnlyShowIn", "")
        if only and not any(x in only for x in ("GNOME", "ubuntu")):
            continue
        installed.add(bid)

def gs_get(sc, k):
    return subprocess.check_output(["gsettings", "get", sc, k], text=True, stderr=subprocess.DEVNULL).strip()

def gs_set(sc, k, v):
    subprocess.check_call(["gsettings", "set", sc, k, v])

def parse_list(val):
    if not val or val.startswith("@as"):
        return []
    v = ast.literal_eval(val)
    return [str(x) for x in v] if isinstance(v, list) else []

def fmt_list(items):
    if not items:
        return "[]"
    return "[" + ", ".join("'" + x.replace("'", "\\'") + "'" for x in items) + "]"

favs = set(parse_list(gs_get("org.gnome.shell", "favorite-apps"))) if has_dbus else set()
cur_children = parse_list(gs_get("org.gnome.desktop.app-folders", "folder-children")) if has_dbus else []
cur_picker = gs_get("org.gnome.shell", "app-picker-layout") if has_dbus else ""

# Proposed HellsKitchen OS Launchpad-inspired folders (simple English, zero emoji)
PROPOSED = [
    ("Development", "Development", [
        "antigravity-ide.desktop",
        "org.gnome.Ptyxis.desktop",
        "org.gnome.TextEditor.desktop",
        "org.gnome.Sysprof.desktop",
        "vim.desktop",
        "info.desktop",
    ]),
    ("AI-Workspace", "AI Workspace", [
        "chatgpt.desktop",
        "hellskitchen-gemini.desktop",
        "antigravity-app.desktop",
    ]),
    ("Productivity", "Productivity", [
        "onlyoffice-desktopeditors.desktop",
        "md.obsidian.Obsidian.desktop",
        "org.gnome.Calculator.desktop",
        "org.gnome.Papers.desktop",
        "org.gnome.Loupe.desktop",
    ]),
    ("Communication", "Communication", [
        "hellskitchen-whatsapp.desktop",
        "telegram-desktop.desktop",
        "org.localsend.localsend_app.desktop",
    ]),
    ("Utilities", "Utilities", [
        "org.gnome.clocks.desktop",
        "org.gnome.Characters.desktop",
        "org.gnome.Yelp.desktop",
        "org.gnome.font-viewer.desktop",
    ]),
    ("System", "System", [
        "org.gnome.Settings.desktop",
        "net.nokyan.Resources.desktop",
        "firmware-updater_firmware-updater.desktop",
        "desktop-security-center_desktop-security-center.desktop",
        "update-manager.desktop",
        "timeshift-gtk.desktop",
        "com.mattjakeman.ExtensionManager.desktop",
        "btop.desktop",
        "org.gnome.baobab.desktop",
        "org.gnome.DiskUtility.desktop",
        "org.gnome.Logs.desktop",
        "org.gnome.seahorse.Application.desktop",
        "nm-connection-editor.desktop",
        "org.freedesktop.IBus.Setup.desktop",
        "gnome-language-selector.desktop",
    ]),
]

# Avoid duplicate membership across proposed folders
assigned = set()
plan = []
skipped_folders = []

for fid, fname, candidates in PROPOSED:
    present = []
    for app_id in candidates:
        if app_id in installed and app_id not in assigned:
            present.append(app_id)
            assigned.add(app_id)
    visible_non_fav = [a for a in present if a not in favs]
    # GNOME hides Dock favorites from app grid; never create empty or 1-visible-app folders!
    if len(visible_non_fav) >= 2:
        plan.append((fid, fname, present, visible_non_fav))
    else:
        skipped_folders.append((fid, fname, present, visible_non_fav))

print("\n=== Proposed Native GNOME App Folder Plan ===")
print(f"Detected visible desktop apps : {len(installed)}")
print(f"Dock favorites (kept pinned)  : {len(favs)}")
for fid, fname, all_apps, vis_apps in plan:
    print(f"  [CREATE/UPDATE] {fname:14s} (id={fid}): {len(all_apps)} assigned / {len(vis_apps)} visible in grid")
    for a in all_apps:
        tag = " (in Dock — hidden from grid)" if a in favs else ""
        print(f"      - {a}{tag}")

for fid, fname, all_apps, vis_apps in skipped_folders:
    print(f"  [SKIP]          {fname:14s} (id={fid}): only {len(vis_apps)} visible non-Dock app(s) ({vis_apps}) — avoiding empty/1-app folder!")

# Keep unrelated existing folders untouched!
managed_ids = [p[0] for p in plan]
preserved_ids = [x for x in cur_children if x not in [f[0] for f in PROPOSED]]
final_children = preserved_ids + [x for x in managed_ids if x not in preserved_ids]
print(f"\nPreserved unrelated folders   : {preserved_ids if preserved_ids else '(none)'}")
print(f"Resulting folder-children     : {final_children}")
print("Dock favorites, ordering, and app-picker-layout: UNTOUCHED (no blind reset!).")

if not do_apply:
    print("\n[DRY-RUN] Complete. Re-run with --apply on your live GNOME Wayland session.")
    sys.exit(0)

# Save timestamped backup once (before first Phase 19B apply)
if not os.path.isfile(ptr_file):
    os.makedirs(backup_root, exist_ok=True)
    snap = {
        "folder_children": cur_children,
        "folder_children_raw": gs_get("org.gnome.desktop.app-folders", "folder-children"),
        "app_picker_layout_raw": cur_picker,
        "managed_ids": managed_ids,
        "folders": {},
    }
    for fid in set(cur_children + [f[0] for f in PROPOSED]):
        sc = f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{fid}/"
        snap["folders"][fid] = {
            "existed": fid in cur_children,
            "name": gs_get(sc, "name"),
            "apps": gs_get(sc, "apps"),
            "categories": gs_get(sc, "categories"),
            "excluded_apps": gs_get(sc, "excluded-apps"),
            "translate": gs_get(sc, "translate"),
        }
    with open(backup_file, "w", encoding="utf-8") as fh:
        json.dump(snap, fh, indent=2)
    with open(ptr_file, "w", encoding="utf-8") as fh:
        fh.write(backup_file + "\n")
    print(f"\nSaved backup: {backup_file}")

# Apply folders idempotently
for fid, fname, all_apps, _ in plan:
    sc = f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{fid}/"
    gs_set(sc, "name", f"'{fname}'")
    gs_set(sc, "translate", "false")
    gs_set(sc, "apps", fmt_list(all_apps))
    gs_set(sc, "categories", "[]")
    gs_set(sc, "excluded-apps", "[]")
    print(f"[APPLIED] Folder '{fname}' ({fid}) -> {len(all_apps)} apps")

gs_set("org.gnome.desktop.app-folders", "folder-children", fmt_list(final_children))
print(f"[APPLIED] folder-children -> {final_children}")
print("\nNote: Open GNOME Overview -> App Grid (Super+A) to inspect visually.")
print("Tip: Reordering top-level icons/folders supports manual drag-and-drop cleanly in GNOME 50.")
PY
