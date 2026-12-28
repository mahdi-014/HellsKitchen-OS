#!/usr/bin/env bash
# HellsKitchen OS — Phase 13B: User-Level Dev Environment Check & Backup
# Non-root. Preserves system Python, Zsh, Starship, Bash, Git, and Antigravity.
# Checks PATH duplicates and saves timestamped baseline manifest.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_DIR="${REPO_ROOT}/backups/phase13-dev-$(date +%Y%m%d-%H%M%S)"

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Previewing Phase 13B (user-level dev verification & snapshot)."
else
  mkdir -p "${BACKUP_DIR}"
  {
    echo "# Phase 13 Dev Environment Snapshot"
    for c in gcc g++ gdb make cmake ninja pkg-config python3 node npm npx sqlite3 git gh uv; do
      p="$(command -v "${c}" 2>/dev/null || echo 'missing')"
      echo "${c}=${p}"
    done
  } > "${BACKUP_DIR}/tools-baseline.txt"
  echo "Saved tool baseline: ${BACKUP_DIR}/tools-baseline.txt"
fi

echo "=== PATH Duplicate Check ==="
DUPES="$(tr ':' '\n' <<< "${PATH}" | sort | uniq -d)"
if [[ -z "${DUPES}" ]]; then
  echo "[OK] No duplicate entries in PATH"
else
  echo "[WARN] Duplicate PATH entries detected:"
  echo "${DUPES}" | sed 's/^/  - /'
fi

echo "=== Verify ~/Development Structure Preserved ==="
for d in Academic Personal Web Python AI OpenSource Practice Playground; do
  [[ -d "${HOME}/Development/${d}" ]] && echo "[OK] ~/Development/${d}" || echo "[INFO] Missing ~/Development/${d} (not created automatically)"
done

echo "=== Templates Available ==="
ls -1 "${REPO_ROOT}/templates/" | sed 's/^/  - /'

echo ""
echo "Zero global pip/npm packages modified. Zero shell frameworks installed."
echo "Next: /home/mahdi/Ubuntu-Setup/scripts/13-dev-verify.sh"
