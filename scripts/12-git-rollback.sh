#!/usr/bin/env bash
# HellsKitchen OS — Phase 12 Targeted Rollback
# Restores ONLY project-managed Git settings from ~/.local/state/hellskitchen-git-backup.
# Never deletes ~/Development/*, never touches SSH keys, never removes packages.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_ROOT="${HOME}/.local/state/hellskitchen-git-backup"
LATEST_PTR="${BACKUP_ROOT}/latest.path"

if [[ ! -f "${LATEST_PTR}" ]]; then
  echo "INFO: No Phase 12 rollback state found."
  exit 0
fi

BACKUP_DIR="$(cat "${LATEST_PTR}")"
STATE_FILE="${BACKUP_DIR}/managed-keys.tsv"

if [[ ! -f "${STATE_FILE}" ]]; then
  echo "ERROR: Missing state file: ${STATE_FILE}" >&2
  exit 1
fi

echo "Rolling back project-managed Git keys..."
COUNT=0
while IFS=$'\t' read -r key mode value; do
  [[ -z "${key}" || "${key}" == \#* ]] && continue
  if [[ "${mode}" == "UNSET" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] UNSET: ${key}"
    else
      git config --global --unset "${key}" 2>/dev/null || true
      echo "UNSET: ${key}"
    fi
  elif [[ "${mode}" == "EXPLICIT" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] RESTORE: ${key}"
    else
      git config --global "${key}" "${value}"
      echo "RESTORED: ${key}"
    fi
  fi
  COUNT=$((COUNT + 1))
done < "${STATE_FILE}"

echo "Phase 12 rollback finished (${COUNT} keys processed)."
echo "Note: ~/Development/ directories, Git identity, SSH keys, and packages were preserved untouched."
