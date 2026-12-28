#!/usr/bin/env bash
# HellsKitchen OS — Phase 19D Touchpad Rollback (Non-Root)
# Usage: ./19-input-rollback.sh [--dry-run]
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"
PTR="${BACKUP_ROOT}/phase19d-touchpad-latest.path"

if [[ ! -f "${PTR}" ]]; then
  echo "[INFO] No Phase 19D touchpad backup pointer found — nothing to roll back."
  exit 0
fi

SF="$(cat "${PTR}")"
if [[ ! -f "${SF}" ]]; then
  echo "ERROR: Backup file missing: ${SF}" >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would restore original touchpad settings from ${SF}:"
  cat "${SF}"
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

rm -f "${PTR}"
echo "Phase 19D rollback complete. External mouse untouched."
