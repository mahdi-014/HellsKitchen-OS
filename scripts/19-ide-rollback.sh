#!/usr/bin/env bash
# HellsKitchen OS — Antigravity IDE Repair Rollback
# Restores previous desktop entry, Super+Shift+I shortcut, AppArmor profile & /opt state.
# Default: read-only preview. Explicit --apply + interactive YES required for sudo steps.
# NEVER touches /opt/Antigravity/, antigravity-app, ~/.local/opt/antigravity-ide, or user data.
set -euo pipefail

DO_APPLY=0
[[ "${1:-}" == "--apply" ]] && DO_APPLY=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Run as NORMAL user (NOT root)." >&2
  exit 1
fi

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"
PTR="${BACKUP_ROOT}/phase19-ide-repair-latest.path"
if [[ ! -f "${PTR}" ]]; then
  echo "[INFO] No Phase 19 IDE repair backup pointer found — nothing to roll back."
  exit 0
fi

BDIR="$(cat "${PTR}")"
if [[ ! -d "${BDIR}" ]]; then
  echo "ERROR: Backup directory missing: ${BDIR}" >&2
  exit 1
fi

TARGET_DIR="/opt/antigravity-ide"
APPARMOR_PROFILE="/etc/apparmor.d/antigravity-ide"
DESKTOP_FILE="${HOME}/.local/share/applications/antigravity-ide.desktop"
CUSTOM_SCHEMA="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-antigravity-ide/"

HAD_PREV="$(cat "${BDIR}/had-prev-opt.flag" 2>/dev/null || echo '0')"
PREV_BAK="$(cat "${BDIR}/prev-opt-path.txt" 2>/dev/null || echo '')"
HAD_AA="$(cat "${BDIR}/had-apparmor.flag" 2>/dev/null || echo '0')"

echo "=== Planned Rollback from ${BDIR} ==="
echo "  1. Restore/remove ${APPARMOR_PROFILE} (had_prev=${HAD_AA})"
if [[ "${HAD_PREV}" == "1" && -n "${PREV_BAK}" ]]; then
  echo "  2. Restore ${PREV_BAK} -> ${TARGET_DIR}"
else
  echo "  2. Remove ${TARGET_DIR} (old ~/.local/opt/antigravity-ide untouched)"
fi
[[ -f "${BDIR}/antigravity-ide.desktop.bak" ]] && echo "  3. Restore ${DESKTOP_FILE}"
[[ -f "${BDIR}/shortcut-command.orig" ]] && echo "  4. Restore Super+Shift+I command"

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "[DRY-RUN] Re-run with --apply to execute rollback."
  exit 0
fi

read -r -p "Type YES to roll back the /opt/antigravity-ide repair: " CONFIRM
[[ "${CONFIRM}" == "YES" ]] || { echo "Aborted."; exit 1; }

if [[ "${HAD_AA}" == "1" && -f "${BDIR}/apparmor-antigravity-ide.bak" ]]; then
  sudo cp -p "${BDIR}/apparmor-antigravity-ide.bak" "${APPARMOR_PROFILE}"
  sudo apparmor_parser -r "${APPARMOR_PROFILE}"
  echo "[RESTORED] ${APPARMOR_PROFILE}"
elif [[ -f "${APPARMOR_PROFILE}" ]]; then
  sudo apparmor_parser -R "${APPARMOR_PROFILE}" 2>/dev/null || true
  sudo rm -f "${APPARMOR_PROFILE}"
  echo "[REMOVED] ${APPARMOR_PROFILE}"
fi

if [[ "${HAD_PREV}" == "1" && -n "${PREV_BAK}" && -d "${PREV_BAK}" ]]; then
  sudo rm -rf "${TARGET_DIR}"
  sudo mv "${PREV_BAK}" "${TARGET_DIR}"
  echo "[RESTORED] ${PREV_BAK} -> ${TARGET_DIR}"
elif [[ -d "${TARGET_DIR}" ]]; then
  sudo rm -rf "${TARGET_DIR}"
  echo "[REMOVED] ${TARGET_DIR}"
fi

if [[ -f "${BDIR}/antigravity-ide.desktop.bak" ]]; then
  cp -p "${BDIR}/antigravity-ide.desktop.bak" "${DESKTOP_FILE}"
  update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true
  echo "[RESTORED] ${DESKTOP_FILE}"
fi

if [[ -f "${BDIR}/shortcut-command.orig" && -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  ORIG_CMD="$(cat "${BDIR}/shortcut-command.orig")"
  ORIG_CMD="${ORIG_CMD#\'}"
  ORIG_CMD="${ORIG_CMD%\'}"
  [[ -n "${ORIG_CMD}" ]] && gsettings set "${CUSTOM_SCHEMA}" command "${ORIG_CMD}" && echo "[RESTORED] Super+Shift+I -> ${ORIG_CMD}"
fi

rm -f "${PTR}"
echo "Rollback complete. Working /opt/Antigravity/antigravity-app and ~/.local/opt/antigravity-ide untouched."
