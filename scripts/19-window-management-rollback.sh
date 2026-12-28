#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A.2 Independent Component Rollback (Non-Root)
# Usage:
#   ./19-window-management-rollback.sh --smart-placement [--dry-run]
#   ./19-window-management-rollback.sh --dock-preview    [--dry-run]
#   ./19-window-management-rollback.sh --tiling-popup    [--dry-run]
#   ./19-window-management-rollback.sh --all             [--dry-run]
set -euo pipefail

DRY_RUN=0
COMPS=()
for arg in "$@"; do
  case "${arg}" in
    --smart-placement) COMPS+=("smart-placement") ;;
    --dock-preview)    COMPS+=("dock-preview") ;;
    --tiling-popup)    COMPS+=("tiling-popup") ;;
    --all)             COMPS=("smart-placement" "dock-preview" "tiling-popup") ;;
    --dry-run)         DRY_RUN=1 ;;
    -h|--help)
      sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ "${#COMPS[@]}" -eq 0 ]]; then
  COMPS=("smart-placement" "dock-preview" "tiling-popup")
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"

for comp in "${COMPS[@]}"; do
  ptr="${BACKUP_ROOT}/phase19a2-${comp}-latest.path"
  if [[ ! -f "${ptr}" ]]; then
    echo "[INFO] ${comp}: no Phase 19A.2 backup pointer found (nothing to roll back)."
    continue
  fi
  state_file="$(cat "${ptr}")"
  if [[ ! -f "${state_file}" ]]; then
    echo "[WARN] ${comp}: backup file missing (${state_file})."
    continue
  fi
  IFS=$'\t' read -r schema key mode orig < "${state_file}"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] ${comp}: restore ${schema}.${key} (${mode} -> ${orig})"
    continue
  fi
  if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "[WARN] ${comp}: DBUS_SESSION_BUS_ADDRESS unset — skipped live restore."
    continue
  fi
  if [[ "${mode}" == "UNSET" ]]; then
    gsettings reset "${schema}" "${key}"
    echo "[RESET] ${comp}: ${schema}.${key} -> schema default (${orig})"
  else
    gsettings set "${schema}" "${key}" "${orig}"
    echo "[RESTORED] ${comp}: ${schema}.${key} -> ${orig}"
  fi
  rm -f "${ptr}"
done

echo "Phase 19A.2 rollback complete. Historical backup .tsv files preserved."
