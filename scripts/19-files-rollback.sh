#!/usr/bin/env bash
# HellsKitchen OS — Phase 19C Independent Nautilus Rollback (Non-Root)
# Usage:
#   ./19-files-rollback.sh --bookmarks   [--dry-run]
#   ./19-files-rollback.sh --preferences [--dry-run]
#   ./19-files-rollback.sh --all         [--dry-run]
# Strips ONLY Phase 19C-added bookmarks — preserves subsequent user bookmarks & symlinks!
set -euo pipefail

DO_BM=0; DO_PREFS=0; ANY=0; DRY_RUN=0
for arg in "$@"; do
  case "${arg}" in
    --bookmarks)   DO_BM=1; ANY=1 ;;
    --preferences) DO_PREFS=1; ANY=1 ;;
    --all)         DO_BM=1; DO_PREFS=1; ANY=1 ;;
    --dry-run)     DRY_RUN=1 ;;
    -h|--help)     sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done
[[ "${ANY}" -eq 0 ]] && { DO_BM=1; DO_PREFS=1; }

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"

if [[ "${DO_BM}" -eq 1 ]]; then
  PTR="${BACKUP_ROOT}/phase19c-bookmarks-latest.path"
  BM_FILE="${HOME}/.config/gtk-3.0/bookmarks"
  if [[ ! -f "${PTR}" ]]; then
    echo "[INFO] --bookmarks: no Phase 19C bookmark backup pointer found."
  else
    BD="$(cat "${PTR}")"
    MP="${BD}/bookmarks-meta.json"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] Would remove only Phase 19C-added bookmarks from ${BM_FILE} (preserving user edits)."
    elif [[ -f "${MP}" ]]; then
      python3 - "${MP}" "${BM_FILE}" <<'PY'
import json, os, sys
meta = json.load(open(sys.argv[1]))
bm = sys.argv[2]
added = set(meta.get("added_lines", []))
if os.path.lexists(bm):
    cur = [l.rstrip("\n") for l in open(bm, encoding="utf-8", errors="replace")]
    kept = [l for l in cur if l.strip() and l.strip() not in added]
    if kept:
        open(bm, "w", encoding="utf-8").write("\n".join(kept) + "\n")
        print(f"[RESTORED] Stripped Phase 19C entries; preserved {len(kept)} user bookmark(s) in {bm}")
    elif os.path.islink(bm):
        open(bm, "w", encoding="utf-8").write("")
        print(f"[RESTORED] Cleared Phase 19C entries; preserved empty symlink {bm}")
    elif not meta.get("existed"):
        os.remove(bm)
        print(f"[REMOVED] {bm} (did not exist prior to Phase 19C)")
    else:
        open(bm, "w", encoding="utf-8").write("")
        print(f"[RESTORED] Emptied {bm} (existed before Phase 19C)")
PY
      rm -f "${PTR}"
    fi
  fi
fi

if [[ "${DO_PREFS}" -eq 1 ]]; then
  PTR="${BACKUP_ROOT}/phase19c-prefs-latest.path"
  if [[ ! -f "${PTR}" ]]; then
    echo "[INFO] --preferences: no Phase 19C preferences backup pointer found."
  else
    SF="$(cat "${PTR}")"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] Would restore Nautilus/FileChooser keys from ${SF}."
    elif [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
      echo "[WARN] DBUS_SESSION_BUS_ADDRESS unset — skipped live preference restore."
    elif [[ -f "${SF}" ]]; then
      while IFS=$'\t' read -r sc k mode orig; do
        [[ "${sc}" == \#* || -z "${sc}" ]] && continue
        if [[ "${mode}" == "UNSET" ]]; then
          gsettings reset "${sc}" "${k}"
          echo "[RESET] ${sc}.${k} -> default (${orig})"
        else
          gsettings set "${sc}" "${k}" "${orig}"
          echo "[RESTORED] ${sc}.${k} -> ${orig}"
        fi
      done < "${SF}"
      rm -f "${PTR}"
    fi
  fi
fi

echo "Phase 19C rollback complete."
