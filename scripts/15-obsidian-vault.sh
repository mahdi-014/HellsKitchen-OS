#!/usr/bin/env bash
# HellsKitchen OS — Phase 15: Create Obsidian Knowledge Vault (Idempotent, No Overwrite)
# Path: ~/Documents/Mahdi-Knowledge-Base/ (Markdown-only, no community plugins, no cloud sync).
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

SRC_VAULT="/home/mahdi/Ubuntu-Setup/configs/obsidian-vault"
VAULT="${HOME}/Documents/Mahdi-Knowledge-Base"

DIRS=(
  00-Inbox
  01-University
  02-Programming
  03-DSA
  04-Software-Engineering
  05-AI-ML
  06-Research
  07-Projects
  08-AI-Prompts
  09-Daily-Notes
  10-Resources
  11-Templates
  12-Archive
)

echo "=== Vault Target: ${VAULT} ==="
for d in "${DIRS[@]}"; do
  target="${VAULT}/${d}"
  if [[ -d "${target}" ]]; then
    echo "OK (exists): ${d}/"
  elif [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] MKDIR: ${target}"
  else
    mkdir -p "${target}"
    echo "CREATED: ${d}/"
  fi
done

COPIED=0
PRESERVED=0
while IFS= read -r src; do
  rel="${src#${SRC_VAULT}/}"
  dst="${VAULT}/${rel}"
  if [[ -f "${dst}" ]]; then
    PRESERVED=$((PRESERVED + 1))
    echo "OK (preserved existing): ${rel}"
  elif [[ "${DRY_RUN}" -eq 1 ]]; then
    COPIED=$((COPIED + 1))
    echo "[DRY-RUN] COPY: ${rel}"
  else
    mkdir -p "$(dirname "${dst}")"
    cp "${src}" "${dst}"
    COPIED=$((COPIED + 1))
    echo "COPIED: ${rel}"
  fi
done < <(find "${SRC_VAULT}" -type f -name '*.md' | sort)

echo ""
echo "SUMMARY: Copied=${COPIED} Preserved=${PRESERVED}"
echo "To open in Obsidian: Launch Obsidian -> 'Open folder as vault' -> select ${VAULT}"
echo "Recommended native dark setup: Settings -> Appearance -> Base color scheme: Dark (zero community plugins needed)."
