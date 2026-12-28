#!/usr/bin/env bash
# HellsKitchen OS — Phase 10 Targeted Rollback
# Restores ONLY the exact shortcut keys modified by 10-productivity.sh
# and removes only the hellskitchen-antigravity custom keybinding entry.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase10-latest-state.path"
CUSTOM_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-antigravity/"

if [[ ! -f "${LATEST_PTR}" ]]; then
  echo "INFO: No Phase 10 rollback state pointer found (${LATEST_PTR})."
  exit 0
fi

STATE_FILE="$(cat "${LATEST_PTR}")"
if [[ ! -f "${STATE_FILE}" ]]; then
  echo "ERROR: State file not found: ${STATE_FILE}" >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside your active GNOME session." >&2
  exit 1
fi

echo "Rolling back from: ${STATE_FILE}"
COUNT=0
while IFS=$'\t' read -r schema key mode value; do
  [[ -z "${schema}" || "${schema}" == \#* ]] && continue
  if [[ "${mode}" == "UNSET" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] RESET: ${schema}.${key}"
    else
      gsettings reset "${schema}" "${key}"
      echo "RESET: ${schema}.${key} -> default"
    fi
  elif [[ "${mode}" == "EXPLICIT" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] RESTORE: ${schema}.${key} -> ${value}"
    else
      gsettings set "${schema}" "${key}" "${value}"
      echo "RESTORED: ${schema}.${key} -> ${value}"
    fi
  fi
  COUNT=$((COUNT + 1))
done < "${STATE_FILE}"

# Clean up our dedicated custom keybinding node only.
if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] dconf reset -f ${CUSTOM_PATH}"
else
  dconf reset -f "${CUSTOM_PATH}"
  echo "CLEANED: ${CUSTOM_PATH}"
fi

echo "Phase 10 rollback finished (${COUNT} keys processed)."
