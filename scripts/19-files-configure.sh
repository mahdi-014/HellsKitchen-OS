#!/usr/bin/env bash
# HellsKitchen OS — Phase 19C Native Nautilus File Manager Configuration
# Default: read-only preview. Explicit --apply required. NEVER runs as root/sudo.
#
# Component flags (combine freely; if none given, selects --bookmarks + --preferences):
#   --bookmarks      Add existing workspace bookmarks to ~/.config/gtk-3.0/bookmarks
#                    (AI Workspace, Development, Academic, Personal Projects, Knowledge Base)
#   --preferences    Ensure verified native sorting, double-click, hidden=false, Trash & thumbnails
#                    (does NOT force global list-view — Nautilus 50 lacks per-folder GSettings!)
#   --all            Both --bookmarks and --preferences
#
# Never creates directories, never moves/renames/deletes files, never alters file permissions.
set -euo pipefail

DO_APPLY=0
DO_BM=0
DO_PREFS=0
ANY=0

for arg in "$@"; do
  case "${arg}" in
    --apply)       DO_APPLY=1 ;;
    --dry-run)     DO_APPLY=0 ;;
    --bookmarks)   DO_BM=1; ANY=1 ;;
    --preferences) DO_PREFS=1; ANY=1 ;;
    --all)         DO_BM=1; DO_PREFS=1; ANY=1 ;;
    -h|--help)     sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

[[ "${ANY}" -eq 0 ]] && { DO_BM=1; DO_PREFS=1; }

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "[PREVIEW/DRY-RUN] Zero changes will be made. Pass --apply to configure Nautilus."
fi

if [[ "${DO_APPLY}" -eq 1 && "${DO_PREFS}" -eq 1 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside your active GNOME Wayland session." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/phase19c-${STAMP}"

# --- 1. NATIVE GTK / NAUTILUS SIDEBAR BOOKMARKS ---
if [[ "${DO_BM}" -eq 1 ]]; then
  echo ""
  echo "=== 1. Sidebar Bookmarks (~/.config/gtk-3.0/bookmarks) ==="
  DO_APPLY="${DO_APPLY}" BACKUP_ROOT="${BACKUP_ROOT}" BACKUP_DIR="${BACKUP_DIR}" python3 - <<'PY'
import json, os, shutil, urllib.parse

do_apply = os.environ["DO_APPLY"] == "1"
backup_root = os.environ["BACKUP_ROOT"]
backup_dir = os.environ["BACKUP_DIR"]
home = os.path.expanduser("~")
bm_dir = os.path.join(home, ".config/gtk-3.0")
bm_file = os.path.join(bm_dir, "bookmarks")
ptr = os.path.join(backup_root, "phase19c-bookmarks-latest.path")

# Requested bookmarks (strictly added ONLY when the directory already exists!)
TARGETS = [
    (os.path.join(home, "AI-Workspace"), "AI Workspace"),
    (os.path.join(home, "Development"), "Development"),
    (os.path.join(home, "Development/Academic"), "Academic"),
    (os.path.join(home, "Development/Personal"), "Personal Projects"),
    (os.path.join(home, "Documents/Mahdi-Knowledge-Base"), "Knowledge Base"),
]

existing_lines = []
existing_uris = set()
existing_labels = set()

if os.path.isfile(bm_file):
    with open(bm_file, encoding="utf-8", errors="replace") as fh:
        for line in fh:
            s = line.strip()
            if not s:
                continue
            existing_lines.append(s)
            parts = s.split(" ", 1)
            uri = parts[0].rstrip("/")
            existing_uris.add(uri)
            if len(parts) == 2:
                existing_labels.add(parts[1].strip().lower())
            else:
                existing_labels.add(urllib.parse.unquote(uri.rsplit("/", 1)[-1]).lower())

to_add = []
for path, label in TARGETS:
    if not os.path.isdir(path):
        print(f"  [SKIP] {label}: directory absent ({path})")
        continue
    uri = "file://" + urllib.parse.quote(path, safe="/")
    norm_uri = uri.rstrip("/")
    if norm_uri in existing_uris:
        print(f"  [OK] Already bookmarked (URI): {label} -> {path}")
        continue
    if label.lower() in existing_labels:
        print(f"  [OK] Label already present (preserving user bookmark): {label}")
        continue
    line = f"{uri} {label}"
    to_add.append(line)
    print(f"  [{'ADD' if do_apply else 'DRY-RUN ADD'}] {line}")

if not to_add:
    print("  No new bookmarks needed (already compliant or directories absent).")
elif do_apply:
    os.makedirs(bm_dir, exist_ok=True)
    if not os.path.isfile(ptr):
        os.makedirs(backup_dir, exist_ok=True)
        meta = {
            "existed": os.path.lexists(bm_file),
            "is_symlink": os.path.islink(bm_file),
            "symlink_target": os.readlink(bm_file) if os.path.islink(bm_file) else None,
            "added_lines": to_add,
        }
        if os.path.isfile(bm_file) and not os.path.islink(bm_file):
            shutil.copy2(bm_file, os.path.join(backup_dir, "bookmarks.orig"))
        with open(os.path.join(backup_dir, "bookmarks-meta.json"), "w", encoding="utf-8") as fh:
            json.dump(meta, fh, indent=2)
        with open(ptr, "w", encoding="utf-8") as fh:
            fh.write(backup_dir + "\n")
        print(f"  Saved backup: {backup_dir}")
    else:
        # Track newly added lines across repeated applies for clean rollback
        bdir = open(ptr).read().strip()
        mp = os.path.join(bdir, "bookmarks-meta.json")
        if os.path.isfile(mp):
            meta = json.load(open(mp))
            for l in to_add:
                if l not in meta["added_lines"]:
                    meta["added_lines"].append(l)
            json.dump(meta, open(mp, "w"), indent=2)

    all_lines = existing_lines + to_add
    with open(bm_file, "w", encoding="utf-8") as fh:
        fh.write("\n".join(all_lines) + "\n")
    print(f"  [APPLIED] Added {len(to_add)} bookmark(s) to {bm_file} (existing preserved).")
PY
fi

# --- 2. NATIVE NAUTILUS & FILECHOOSER PREFERENCES ---
if [[ "${DO_PREFS}" -eq 1 ]]; then
  echo ""
  echo "=== 2. Native Nautilus & FileChooser Preferences ==="
  echo "  [INFO] default-folder-viewer NOT modified (Nautilus 50 lacks per-folder GSettings; use Ctrl+1/Ctrl+2)."

  PREFS=(
    "org.gnome.nautilus.preferences|default-sort-order|'name'|Alphabetical natural sort"
    "org.gnome.nautilus.preferences|default-sort-in-reverse-order|false|Ascending sort order"
    "org.gnome.nautilus.preferences|click-policy|'double'|Double-click to open"
    "org.gnome.nautilus.preferences|show-hidden-files|false|Hidden files off by default (Ctrl+H preserved)"
    "org.gnome.nautilus.preferences|always-use-location-entry|false|Path bar default (Ctrl+L preserved)"
    "org.gnome.nautilus.preferences|show-delete-permanently|false|Keep Trash & safe delete confirmations"
    "org.gnome.nautilus.preferences|show-image-thumbnails|'local-only'|Keep local thumbnails"
    "org.gtk.Settings.FileChooser|sort-directories-first|true|GTK3 dialogs: folders before files"
    "org.gtk.gtk4.Settings.FileChooser|sort-directories-first|true|GTK4 dialogs: folders before files"
  )

  PTR="${BACKUP_ROOT}/phase19c-prefs-latest.path"
  STATE_FILE="${BACKUP_DIR}/nautilus-prefs.tsv"

  for item in "${PREFS[@]}"; do
    IFS='|' read -r sc k val label <<< "${item}"
    if ! gsettings list-keys "${sc}" 2>/dev/null | grep -qx "${k}"; then
      echo "  [SKIP] ${label}: ${sc}.${k} absent"
      continue
    fi
    cur="$(gsettings get "${sc}" "${k}" 2>/dev/null || echo '')"
    if [[ "${cur}" == "${val}" ]]; then
      echo "  [OK] Already set: ${label} (${cur})"
      continue
    fi
    if [[ "${DO_APPLY}" -eq 0 ]]; then
      echo "  [DRY-RUN] ${label}: ${sc}.${k}: ${cur} -> ${val}"
      continue
    fi
    if [[ ! -f "${PTR}" ]]; then
      mkdir -p "${BACKUP_DIR}"
      echo "# HellsKitchen Phase 19C Nautilus Prefs Backup (${STAMP})" > "${STATE_FILE}"
      echo "${STATE_FILE}" > "${PTR}"
    fi
    SF="$(cat "${PTR}")"
    if ! grep -qP "^\Q${sc}\E\t\Q${k}\E\t" "${SF}" 2>/dev/null; then
      path="/$(echo "${sc}" | tr '.' '/')/${k}"
      orig_dconf="$(dconf read "${path}" 2>/dev/null || true)"
      if [[ -z "${orig_dconf}" ]]; then
        printf '%s\t%s\tUNSET\t%s\n' "${sc}" "${k}" "${cur}" >> "${SF}"
      else
        printf '%s\t%s\tEXPLICIT\t%s\n' "${sc}" "${k}" "${orig_dconf}" >> "${SF}"
      fi
    fi
    gsettings set "${sc}" "${k}" "${val}"
    echo "  [APPLIED] ${label}: ${sc}.${k}: ${cur} -> ${val}"
  done
fi

echo ""
echo "Untouched: Papirus-Dark, Graphite Blue look, window controls, Dock, focus indicator, scaling, shortcuts, Bangla."
