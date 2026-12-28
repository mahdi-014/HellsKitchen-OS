#!/usr/bin/env bash
# HellsKitchen OS — Phase 19B.2 Independent Web App Integration Rollback (Non-Root)
# Usage:
#   ./19-webapp-rollback.sh --whatsapp [--dry-run]
#   ./19-webapp-rollback.sh --gemini   [--dry-run]
#   ./19-webapp-rollback.sh --all      [--dry-run]
set -euo pipefail

DO_WA=0; DO_GEM=0; ANY=0; DRY_RUN=0
for arg in "$@"; do
  case "${arg}" in
    --whatsapp) DO_WA=1; ANY=1 ;;
    --gemini)   DO_GEM=1; ANY=1 ;;
    --all)      DO_WA=1; DO_GEM=1; ANY=1 ;;
    --dry-run)  DRY_RUN=1 ;;
    -h|--help)  sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done
[[ "${ANY}" -eq 0 ]] && { DO_WA=1; DO_GEM=1; }

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"
APP_DIR="${HOME}/.local/share/applications"

for slug in $([[ "${DO_WA}" -eq 1 ]] && echo whatsapp) $([[ "${DO_GEM}" -eq 1 ]] && echo gemini); do
  PTR="${BACKUP_ROOT}/phase19b2-${slug}-latest.path"
  if [[ ! -f "${PTR}" ]]; then
    echo "[INFO] ${slug}: no Phase 19B.2 backup pointer found."
    continue
  fi
  BD="$(cat "${PTR}")"
  SP="${BD}/${slug}-state.json"
  if [[ ! -f "${SP}" ]]; then
    echo "[WARN] ${slug}: missing state file ${SP}."
    continue
  fi
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] Would restore ${slug} launcher, shortcut, favorite & folder state from ${BD}."
    continue
  fi
  python3 - "${BD}" "${SP}" "${APP_DIR}" <<'PY'
import ast, json, os, shutil, subprocess, sys
bd, sp, app_dir = sys.argv[1], sys.argv[2], sys.argv[3]
st = json.load(open(sp))
has_dbus = bool(os.environ.get("DBUS_SESSION_BUS_ADDRESS"))

def gs_get(sc, k): return subprocess.check_output(["gsettings", "get", sc, k], text=True).strip()
def gs_set(sc, k, v): subprocess.check_call(["gsettings", "set", sc, k, v])
def pl(v): return [] if not v or v.startswith("@as") else list(ast.literal_eval(v))
def fmt(items): return "[]" if not items else "[" + ", ".join("'" + x + "'" for x in items) + "]"

for fname in (st["new_id"], st["old_id"]):
    src = os.path.join(bd, fname)
    if os.path.isfile(src):
        shutil.copy2(src, os.path.join(app_dir, fname))
        print(f"[RESTORED] {app_dir}/{fname}")

if has_dbus:
    if st.get("shortcut_cmd"):
        cmd = st["shortcut_cmd"].strip("'")
        gs_set(st["shortcut_schema"], "command", cmd)
        print(f"[RESTORED] shortcut command -> {cmd}")
    if st.get("favorite_apps") is not None:
        cur_favs = pl(gs_get("org.gnome.shell", "favorite-apps"))
        rest = [st["old_id"] if x == st["new_id"] else x for x in cur_favs]
        gs_set("org.gnome.shell", "favorite-apps", fmt(rest))
        print(f"[RESTORED] favorite-apps slot {st['new_id']} -> {st['old_id']}")
    if st.get("folder_id") and st.get("folder_apps") is not None:
        fsc = f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{st['folder_id']}/"
        cur_f = pl(gs_get(fsc, "apps"))
        rest_f = [st["old_id"] if x == st["new_id"] else x for x in cur_f]
        gs_set(fsc, "apps", fmt(rest_f))
        print(f"[RESTORED] folder {st['folder_id']} slot {st['new_id']} -> {st['old_id']}")
PY
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${APP_DIR}" 2>/dev/null || true
  rm -f "${PTR}"
done

echo "Phase 19B.2 rollback complete."
