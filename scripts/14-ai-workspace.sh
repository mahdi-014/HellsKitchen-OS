#!/usr/bin/env bash
# HellsKitchen OS — Phase 14: Lightweight AI Workspace & Prompt Library
# Creates ~/AI-Workspace/ and copies 15 reusable Markdown prompts idempotently
# (never overwrites user-modified prompt files!). Zero background services.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

SRC_ROOT="/home/mahdi/Ubuntu-Setup/configs/ai-workspace/Prompts"
WS_ROOT="${HOME}/AI-Workspace"

DIRS=(
  "Prompts/Programming"
  "Prompts/Debugging"
  "Prompts/Research"
  "Prompts/Academic"
  "Prompts/Software-Engineering"
  "Prompts/UI-UX"
  "Prompts/Automation"
  "Templates"
  "Notes"
  "Experiments"
)

echo "=== Creating ~/AI-Workspace Structure ==="
for d in "${DIRS[@]}"; do
  target="${WS_ROOT}/${d}"
  if [[ -d "${target}" ]]; then
    echo "OK (exists): ${target}"
  elif [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] MKDIR: ${target}"
  else
    mkdir -p "${target}"
    echo "CREATED: ${target}"
  fi
done

echo ""
echo "=== Copying Reusable Prompts (No Overwrite) ==="
COPIED=0
SKIPPED=0
while IFS= read -r src; do
  rel="${src#${SRC_ROOT}/}"
  dst="${WS_ROOT}/Prompts/${rel}"
  if [[ -f "${dst}" ]]; then
    SKIPPED=$((SKIPPED + 1))
    echo "OK (preserved existing): Prompts/${rel}"
  elif [[ "${DRY_RUN}" -eq 1 ]]; then
    COPIED=$((COPIED + 1))
    echo "[DRY-RUN] COPY: Prompts/${rel}"
  else
    mkdir -p "$(dirname "${dst}")"
    cp "${src}" "${dst}"
    COPIED=$((COPIED + 1))
    echo "COPIED: Prompts/${rel}"
  fi
done < <(find "${SRC_ROOT}" -type f -name '*.md' | sort)

echo ""
echo "SUMMARY: Copied=${COPIED} Preserved=${SKIPPED}"
