#!/usr/bin/env bash
# HellsKitchen OS — Phase 21 WhiteSur Icons & Cursors Rollback (Non-Root)
# Usage: ./scripts/21-whitesur-icons-rollback.sh [--dry-run] [--remove-files]
set -euo pipefail

DRY_RUN=0
REMOVE_FILES=0
for arg in "$@"; do
  case "${arg}" in
    --dry-run)      DRY_RUN=1 ;;
    --remove-files) REMOVE_FILES=1 ;;
    -h|--help)      sed -n '2,3p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"
PTR="${BACKUP_ROOT}/phase21-whitesur-latest.path"

if [[ ! -f "${PTR}" ]]; then
  echo "[INFO] No Phase 21 backup pointer found — nothing to roll back."
  exit 0
fi

SF="$(cat "${PTR}")"
if [[ ! -f "${SF}" ]]; then
  echo "ERROR: Backup file missing: ${SF}" >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would restore from ${SF}:"
  cat "${SF}"
  [[ "${REMOVE_FILES}" -eq 1 ]] && echo "[DRY-RUN] Would remove ~/.local/share/icons/WhiteSur*"
  exit 0
fi

if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside active GNOME Wayland session." >&2
  exit 1
fi

while IFS=$'\t' read -r sc k mode orig; do
  [[ "${sc}" == \#* || -z "${sc}" ]] && continue
  if [[ "${mode}" == "UNSET" ]]; then
    gsettings reset "${sc}" "${k}"
    echo "[RESET] ${sc}.${k} -> schema default (${orig})"
  else
    gsettings set "${sc}" "${k}" "${orig}"
    echo "[RESTORED] ${sc}.${k} -> ${orig}"
  fi
done < "${SF}"

if [[ "${REMOVE_FILES}" -eq 1 ]]; then
  rm -rf "${HOME}/.local/share/icons/WhiteSur"*
  echo "[REMOVED] ~/.local/share/icons/WhiteSur*"
fi

rm -f "${PTR}"
echo "Phase 21 rollback complete. Log out/in once if running apps cache the previous cursor."
