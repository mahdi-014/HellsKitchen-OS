#!/usr/bin/env bash
# HellsKitchen OS — Phase 19B Independent Rollback (Non-Root)
# Usage:
#   ./19-app-grid-rollback.sh --folders [--dry-run]
#   ./19-app-grid-rollback.sh --icons   [--dry-run]
#   ./19-app-grid-rollback.sh --all     [--dry-run]
# Preserves unrelated user folders & modifications!
set -euo pipefail

DO_FOLDERS=0
DO_ICONS=0
DRY_RUN=0
ANY=0

for arg in "$@"; do
  case "${arg}" in
    --folders) DO_FOLDERS=1; ANY=1 ;;
    --icons)   DO_ICONS=1; ANY=1 ;;
    --all)     DO_FOLDERS=1; DO_ICONS=1; ANY=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) sed -n '2,7p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

[[ "${ANY}" -eq 0 ]] && { DO_FOLDERS=1; DO_ICONS=1; }

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"

if [[ "${DO_FOLDERS}" -eq 1 ]]; then
  PTR="${BACKUP_ROOT}/phase19b-folders-latest.path"
  if [[ ! -f "${PTR}" ]]; then
    echo "[INFO] --folders: no Phase 19B folder backup pointer found."
  else
    BF="$(cat "${PTR}")"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] Would restore folder-children & managed folder keys from ${BF} (keeping unrelated user folders)."
    elif [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
      echo "[WARN] DBUS_SESSION_BUS_ADDRESS unset — skipped live folder rollback."
    else
      python3 - "${BF}" <<'PY'
import ast, json, subprocess, sys
snap = json.load(open(sys.argv[1]))
def gs_get(sc, k):
    return subprocess.check_output(["gsettings", "get", sc, k], text=True).strip()
def gs_set(sc, k, v):
    subprocess.check_call(["gsettings", "set", sc, k, v])
def gs_reset(sc, k):
    subprocess.check_call(["gsettings", "reset", sc, k])
def pl(v):
    return [] if not v or v.startswith("@as") else list(ast.literal_eval(v))

managed = set(snap.get("managed_ids", []))
orig_children = snap.get("folder_children", [])
cur_children = pl(gs_get("org.gnome.desktop.app-folders", "folder-children"))
# Preserve any unrelated folders added by user AFTER Phase 19B!
extra_user = [x for x in cur_children if x not in managed and x not in orig_children]
restored = orig_children + extra_user
for fid, fdata in snap.get("folders", {}).items():
    if fid not in managed:
        continue
    sc = f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{fid}/"
    if fdata.get("existed"):
        for k, col in (("name","name"),("apps","apps"),("categories","categories"),("excluded-apps","excluded_apps"),("translate","translate")):
            gs_set(sc, k, fdata[col])
    else:
        for k in ("name", "apps", "categories", "excluded-apps", "translate"):
            gs_reset(sc, k)
fmt = "[]" if not restored else "[" + ", ".join("'" + x + "'" for x in restored) + "]"
gs_set("org.gnome.desktop.app-folders", "folder-children", fmt)
print(f"[RESTORED] folder-children -> {restored} (preserved user-added folders: {extra_user})")
PY
      rm -f "${PTR}"
    fi
  fi
fi

if [[ "${DO_ICONS}" -eq 1 ]]; then
  PTR="${BACKUP_ROOT}/phase19b-icons-latest.path"
  APP_DIR="${HOME}/.local/share/applications"
  ICON_BASE="${HOME}/.local/share/icons/hicolor"
  if [[ ! -f "${PTR}" ]]; then
    echo "[INFO] --icons: no Phase 19B icon backup pointer found."
  else
    BD="$(cat "${PTR}")"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] Would restore backed-up WhatsApp/Gemini launchers & remove managed icons from ${BD}."
    else
      for name in hellskitchen-whatsapp.desktop hellskitchen-gemini.desktop; do
        [[ -e "${BD}/${name}" || -L "${BD}/${name}" ]] && cp -a "${BD}/${name}" "${APP_DIR}/${name}" && echo "[RESTORED] ${APP_DIR}/${name}"
      done
      for ext in svg png; do
        sub="scalable"; [[ "${ext}" == "png" ]] && sub="256x256"
        for id in hellskitchen-whatsapp hellskitchen-gemini; do
          dst="${ICON_BASE}/${sub}/apps/${id}.${ext}"
          if [[ -e "${BD}/${id}.${ext}" || -L "${BD}/${id}.${ext}" ]]; then
            cp -a "${BD}/${id}.${ext}" "${dst}"
            echo "[RESTORED] ${dst}"
          elif [[ -f "${dst}" ]]; then
            rm -f "${dst}"
            echo "[REMOVED] ${dst}"
          fi
        done
      done
      command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${APP_DIR}" 2>/dev/null || true
      command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -f -t "${ICON_BASE}" >/dev/null 2>&1 || true
      rm -f "${PTR}"
    fi
  fi
fi

echo "Phase 19B rollback complete."
