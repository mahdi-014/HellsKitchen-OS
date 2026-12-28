#!/usr/bin/env bash
# HellsKitchen OS — Phase 18B: Targeted UFW Firewall Rollback
# Restores ONLY the recorded original UFW policies, logging, and enabled/disabled state.
# Never deletes unrelated rules blindly.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${DRY_RUN}" -eq 0 && "${EUID}" -ne 0 ]]; then
  echo "ERROR: Rollback requires root: sudo $0" >&2
  exit 1
fi

PTR="/root/hellskitchen-ufw-backup-latest.path"
if [[ "${DRY_RUN}" -eq 1 && ! -r "${PTR}" ]]; then
  echo "[DRY-RUN] Would read ${PTR}, restore original DEFAULT_* policies, LOGLEVEL, and original ENABLED state."
  exit 0
fi

if [[ ! -f "${PTR}" ]]; then
  echo "ERROR: No backup pointer found at ${PTR}." >&2
  echo "Quick manual disable (if needed): sudo ufw disable" >&2
  exit 1
fi

BACKUP_DIR="$(cat "${PTR}")"
STATE_FILE="${BACKUP_DIR}/state.env"
[[ -f "${STATE_FILE}" ]] || { echo "ERROR: Missing ${STATE_FILE}" >&2; exit 1; }

# shellcheck disable=SC1090
source "${STATE_FILE}"

echo "Restoring original UFW state from: ${BACKUP_DIR}"
echo "  Original ENABLED  : ${ORIG_ENABLED:-no}"
echo "  Original LOGLEVEL : ${ORIG_LOGLEVEL:-low}"
echo "  Original INPUT    : ${DEFAULT_INPUT_POLICY:-DROP}"
echo "  Original OUTPUT   : ${DEFAULT_OUTPUT_POLICY:-ACCEPT}"

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would restore policies, logging, and enabled state (preserving unrelated added rules)."
  exit 0
fi

read -r -p "Restore recorded original UFW state now? [y/N]: " ans
[[ "${ans}" == "y" || "${ans}" == "Y" ]] || { echo "Cancelled."; exit 0; }

# Restore default policies & logging without wiping unrelated user rules.
[[ "${DEFAULT_INPUT_POLICY:-}" == "ACCEPT" ]] && ufw default allow incoming || ufw default deny incoming
[[ "${DEFAULT_OUTPUT_POLICY:-}" == "DROP" ]] && ufw default deny outgoing || ufw default allow outgoing
ufw logging "${ORIG_LOGLEVEL:-low}"

if [[ "${ORIG_ENABLED:-no}" == "no" ]]; then
  ufw disable
  echo "[OK] Restored UFW to disabled state."
else
  ufw reload
  echo "[OK] Reloaded active UFW with original policies."
fi

ufw status verbose
