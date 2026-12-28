#!/usr/bin/env bash
# HellsKitchen OS — Phase 15 Targeted User-Level Rollback
# NEVER deletes ~/Documents/Mahdi-Knowledge-Base/, messages, or installed APT packages.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"

# 1. Restore Phase 15 custom shortcuts
SC_PTR="${BACKUP_DIR}/phase15-shortcuts-latest.path"
if [[ -f "${SC_PTR}" && -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  F="$(cat "${SC_PTR}")"
  if [[ -f "${F}" ]]; then
    VAL="$(cat "${F}")"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] RESTORE custom-keybindings -> ${VAL}"
    else
      gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "${VAL}"
      for slug in obsidian whatsapp telegram localsend; do
        dconf reset -f "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-${slug}/"
      done
      echo "RESTORED Phase 15 shortcuts (preserved Phase 10 & 14 shortcuts)."
    fi
  fi
fi

# 2. Remove WhatsApp web-app launcher
WA="${HOME}/.local/share/applications/hellskitchen-whatsapp.desktop"
if [[ -f "${WA}" ]]; then
  [[ "${DRY_RUN}" -eq 1 ]] && echo "[DRY-RUN] REMOVE ${WA}" || { rm -f "${WA}"; echo "REMOVED ${WA}"; }
fi

# 3. Restore Clipboard Indicator settings if backed up
CB_PTR="${BACKUP_DIR}/phase15-clipboard-latest.path"
if [[ -f "${CB_PTR}" && -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  EXT_DIR="${HOME}/.local/share/gnome-shell/extensions/clipboard-indicator@tudmotu.com"
  GS_ARGS=()
  [[ -f "${EXT_DIR}/schemas/gschemas.compiled" ]] && GS_ARGS=(--schemadir "${EXT_DIR}/schemas")
  while IFS=$'\t' read -r k v; do
    [[ -z "${k}" || "${k}" == \#* ]] && continue
    [[ "${DRY_RUN}" -eq 1 ]] \
      && echo "[DRY-RUN] RESTORE clipboard-indicator.${k} -> ${v}" \
      || gsettings "${GS_ARGS[@]}" set org.gnome.shell.extensions.clipboard-indicator "${k}" "${v}"
  done < "$(cat "${CB_PTR}")"
fi

echo "Phase 15 user-level rollback complete."
echo "Preserved untouched: Obsidian vault notes, Telegram data, APT packages, dock, Phase 10–14 configs."
echo "Optional manual removals (never automatic):"
echo "  sudo apt remove vlc gnome-sushi onlyoffice-desktopeditors obsidian localsend"
echo "  rm -rf ~/.local/opt/telegram ~/.local/share/applications/telegram-desktop.desktop"
