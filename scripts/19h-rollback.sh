#!/usr/bin/env bash
# HellsKitchen OS — Phase 19H Clipboard History Settings Rollback (Non-Root)
# Usage: ./scripts/19h-rollback.sh [--dry-run]
# Restores ONLY backed-up GSettings (toggle-message-tray & extension keys). Zero clipboard data touched.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"
PTR="${BACKUP_ROOT}/phase19h-clipboard-latest.path"

if [[ ! -f "${PTR}" ]]; then
  echo "[INFO] No Phase 19H clipboard backup pointer found — nothing to roll back."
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
  exit 0
fi

if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside active GNOME Wayland session." >&2
  exit 1
fi

while IFS=$'\t' read -r sc k sdir orig; do
  [[ "${sc}" == \#* || -z "${sc}" ]] && continue
  if [[ "${sdir}" == "-" ]]; then
    gsettings set "${sc}" "${k}" "${orig}"
    echo "[RESTORED] ${sc}.${k} -> ${orig}"
  else
    gsettings --schemadir "${sdir}" set "${sc}" "${k}" "${orig}"
    echo "[RESTORED] ${sc}.${k} -> ${orig}"
  fi
done < "${SF}"

rm -f "${PTR}"
echo "Phase 19H rollback complete. Super+V/Super+M restored to prior state."
