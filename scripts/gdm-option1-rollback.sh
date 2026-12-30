#!/usr/bin/env bash
# HellsKitchen OS 2.0 — Rollback GDM3 Option 1 (TTY-safe!)
# Removes ONLY files created by gdm-option1-apply.sh and recompiles GDM3 defaults.
# Usage: sudo ./scripts/gdm-option1-rollback.sh
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "ERROR: Run with sudo: sudo $0" >&2
  exit 1
fi

rm -f /usr/share/gdm/dconf/95-hellskitchen-gdm
echo "[OK] Removed /usr/share/gdm/dconf/95-hellskitchen-gdm"

if [[ -d /usr/share/backgrounds/hellskitchen ]]; then
  rm -rf /usr/share/backgrounds/hellskitchen
  echo "[OK] Removed /usr/share/backgrounds/hellskitchen"
fi

for cdir in /usr/share/icons/We10XOS-cursors /usr/share/icons/WhiteSur-cursors; do
  if [[ -f "${cdir}/.hellskitchen-v2-installed" ]]; then
    rm -rf "${cdir}"
    echo "[OK] Removed ${cdir} (installed by gdm-option1-apply.sh)"
  fi
done

if [[ -x /usr/share/gdm/generate-config ]]; then
  /usr/share/gdm/generate-config
  echo "[OK] Recompiled /var/lib/gdm3/greeter-dconf-defaults"
fi

echo "[DONE] GDM3 Option 1 rolled back cleanly to stock Ubuntu 26.04 defaults."
