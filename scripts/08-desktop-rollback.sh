#!/usr/bin/env bash
# HellsKitchen OS — Phase 08 Rollback
# Restores ONLY the exact settings modified by 08-desktop-native.sh,
# preserving the distinction between UNSET (default) and EXPLICIT values.
set -euo pipefail

DRY_RUN=0
STATE_ARG=""
for arg in "$@"; do
  if [[ "${arg}" == "--dry-run" ]]; then
    DRY_RUN=1
  else
    STATE_ARG="${arg}"
  fi
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase08-latest-state.path"
DING_PTR="${BACKUP_DIR}/phase08-latest-ding.path"

if [[ -n "${STATE_ARG}" ]]; then
  STATE_FILE="${STATE_ARG}"
elif [[ -f "${LATEST_PTR}" ]]; then
  STATE_FILE="$(cat "${LATEST_PTR}")"
else
  echo "ERROR: No Phase 08 state file found at ${LATEST_PTR}" >&2
  echo "Tip: Restore manually from backups/user-session-20261226-220719/dconf/ if needed." >&2
  exit 1
fi

if [[ ! -f "${STATE_FILE}" ]]; then
  echo "ERROR: State file does not exist: ${STATE_FILE}" >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside your active GNOME session." >&2
  exit 1
fi

echo "Restoring from: ${STATE_FILE}"
RESTORED=0
while IFS=$'\t' read -r schema key mode value; do
  [[ -z "${schema}" || "${schema}" == \#* ]] && continue
  if [[ "${mode}" == "UNSET" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] RESET: ${schema}.${key} (was default/unset)"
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
  RESTORED=$((RESTORED + 1))
done < "${STATE_FILE}"

# Restore ding@rastersoft.com extension state if recorded.
if [[ -f "${DING_PTR}" ]]; then
  EXT_FILE="$(cat "${DING_PTR}")"
  if [[ -f "${EXT_FILE}" ]] && command -v gnome-extensions >/dev/null 2>&1; then
    ORIG_DING="$(cat "${EXT_FILE}")"
    if [[ "${ORIG_DING}" == "enabled" ]]; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] ENABLE EXTENSION: ding@rastersoft.com"
      else
        gnome-extensions enable ding@rastersoft.com
        echo "RESTORED: Re-enabled ding@rastersoft.com"
      fi
    fi
  fi
fi

echo "Rollback finished (${RESTORED} settings processed)."
echo "Note: Installed font packages (fonts-inter, fonts-jetbrains-mono) are kept intact."
