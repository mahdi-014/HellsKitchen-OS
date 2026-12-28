#!/usr/bin/env bash
# HellsKitchen OS — Phase 14 Targeted Rollback (User-Level Only)
# Never removes antigravity-app, Firefox, user notes in ~/AI-Workspace, or APT packages.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"

# 1. Restore dock favorites if backed up
DOCK_PTR="${BACKUP_DIR}/phase14-dock-latest.path"
if [[ -f "${DOCK_PTR}" && -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  F="$(cat "${DOCK_PTR}")"
  if [[ -f "${F}" ]]; then
    VAL="$(cat "${F}")"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] RESTORE favorite-apps -> ${VAL}"
    else
      gsettings set org.gnome.shell favorite-apps "${VAL}"
      echo "RESTORED favorite-apps"
    fi
  fi
fi

# 2. Restore custom-keybindings and remove only hellskitchen-{chatgpt,gemini,antigravity-ide,github}
SC_PTR="${BACKUP_DIR}/phase14-shortcuts-latest.path"
if [[ -f "${SC_PTR}" && -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  F="$(cat "${SC_PTR}")"
  if [[ -f "${F}" ]]; then
    VAL="$(cat "${F}")"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] RESTORE custom-keybindings -> ${VAL}"
    else
      gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "${VAL}"
      for slug in chatgpt gemini antigravity-ide github; do
        dconf reset -f "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-${slug}/"
      done
      echo "RESTORED custom-keybindings (preserved hellskitchen-antigravity!)"
    fi
  fi
fi

# 3. Remove Gemini Brave web-app launcher if present
GEMINI_DESKTOP="${HOME}/.local/share/applications/hellskitchen-gemini.desktop"
if [[ -f "${GEMINI_DESKTOP}" ]]; then
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] REMOVE ${GEMINI_DESKTOP}"
  else
    rm -f "${GEMINI_DESKTOP}"
    echo "REMOVED ${GEMINI_DESKTOP}"
  fi
fi

echo "Phase 14 rollback complete."
echo "Note: To remove Obscura manually: rm -f ~/.local/bin/obscura"
echo "Note: ~/AI-Workspace, antigravity-app, Firefox, and installed APT packages were left intact."
