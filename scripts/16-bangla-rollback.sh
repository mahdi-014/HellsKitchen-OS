#!/usr/bin/env bash
# HellsKitchen OS — Phase 16 Targeted Input-Source Rollback (Non-Root)
# Restores ONLY org.gnome.desktop.input-sources.sources. Never removes fonts or English layouts.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

PTR="/home/mahdi/Ubuntu-Setup/backups/phase16-input-latest.path"
if [[ ! -f "${PTR}" ]]; then
  echo "INFO: No Phase 16 input-source backup pointer found."
  exit 0
fi

STATE_FILE="$(cat "${PTR}")"
[[ -f "${STATE_FILE}" ]] || { echo "ERROR: Missing state file: ${STATE_FILE}" >&2; exit 1; }

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside active GNOME session." >&2
  exit 1
fi

IFS=$'\t' read -r mode val < "${STATE_FILE}"
if [[ "${mode}" == "UNSET" ]]; then
  [[ "${DRY_RUN}" -eq 1 ]] && echo "[DRY-RUN] RESET org.gnome.desktop.input-sources sources" || { gsettings reset org.gnome.desktop.input-sources sources; echo "RESET input-sources -> default"; }
else
  [[ "${DRY_RUN}" -eq 1 ]] && echo "[DRY-RUN] RESTORE org.gnome.desktop.input-sources sources -> ${val}" || { gsettings set org.gnome.desktop.input-sources sources "${val}"; echo "RESTORED input-sources -> ${val}"; }
fi

echo "Note: To optionally remove ibus-avro later: sudo apt remove ibus-avro"
