#!/usr/bin/env bash
# HellsKitchen OS — Phase 12C: Interactive Local Git Identity Setup
# Never guesses name/email. Never requests passwords or tokens.
# Stores backup privately in ~/.local/state/hellskitchen-git-backup (mode 700/600).
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

echo "=== Interactive Git Identity Setup (Local Terminal Only) ==="
echo "Tip: To keep your personal email private on GitHub, use your GitHub noreply email:"
echo "     https://github.com/settings/emails -> '<ID>+<username>@users.noreply.github.com'"
echo ""

git config --global --get user.name >/dev/null 2>&1 && echo "Current user.name : configured" || echo "Current user.name : unset"
git config --global --get user.email >/dev/null 2>&1 && echo "Current user.email: configured" || echo "Current user.email: unset"
echo ""

read -r -p "Enter Git commit display name (blank to abort): " git_name
if [[ -z "${git_name}" ]]; then
  echo "Aborted — no changes made."
  exit 0
fi

read -r -p "Enter Git commit email (e.g. GitHub noreply, blank to abort): " git_email
if [[ -z "${git_email}" || "${git_email}" != *"@"* ]]; then
  echo "Aborted — valid email required." >&2
  exit 1
fi

read -r -p "Apply this global Git identity now? [y/N]: " ans
if [[ "${ans}" != "y" && "${ans}" != "Y" ]]; then
  echo "Cancelled — no changes made."
  exit 0
fi

BACKUP_DIR="${HOME}/.local/state/hellskitchen-git-backup/identity-$(date +%Y%m%d-%H%M%S)"
umask 077
mkdir -p "${BACKUP_DIR}"
chmod 700 "${BACKUP_DIR}"
[[ -f "${HOME}/.gitconfig" ]] && cp -p "${HOME}/.gitconfig" "${BACKUP_DIR}/gitconfig.orig"

git config --global user.name "${git_name}"
git config --global user.email "${git_email}"

echo "OK: Git identity configured locally (values intentionally not echoed to logs)."
echo "Private backup saved under ~/.local/state/hellskitchen-git-backup/ (mode 700/600)."
