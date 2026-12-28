#!/usr/bin/env bash
# HellsKitchen OS — Phase 11 Rollback (Project-Managed Modifications ONLY)
# Never removes Bash, never changes login shell, never uninstalls packages.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
LATEST_PTR="${REPO_ROOT}/backups/phase11-latest-backup.path"
ZSHRC="${HOME}/.zshrc"
STARSHIP_DEST="${HOME}/.config/starship.toml"
PALETTE_DEST="${HOME}/.local/share/org.gnome.Ptyxis/palettes/hellskitchen-graphite.palette"
DEV_UUID="48656c6c734b69746368656e44657631"

if [[ ! -f "${LATEST_PTR}" ]]; then
  echo "INFO: No Phase 11 backup pointer found (${LATEST_PTR})."
  exit 0
fi

BACKUP_DIR="$(cat "${LATEST_PTR}")"
echo "Rolling back Phase 11 using: ${BACKUP_DIR}"

# 1. Restore ~/.zshrc (remove only managed block if original existed, else remove file)
if [[ -f "${BACKUP_DIR}/zshrc.existed" ]]; then
  if [[ "$(cat "${BACKUP_DIR}/zshrc.existed")" == "backed_up" && -f "${BACKUP_DIR}/zshrc.orig" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] RESTORE: ${ZSHRC} from zshrc.orig"
    else
      cp -p "${BACKUP_DIR}/zshrc.orig" "${ZSHRC}"
      echo "RESTORED: ${ZSHRC}"
    fi
  elif [[ -f "${ZSHRC}" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] REMOVE managed-only file: ${ZSHRC}"
    else
      rm -f "${ZSHRC}"
      echo "REMOVED: ${ZSHRC} (did not exist prior to Phase 11)"
    fi
  fi
fi

# 2. Restore ~/.config/starship.toml
if [[ -f "${BACKUP_DIR}/starship.existed" ]]; then
  if [[ "$(cat "${BACKUP_DIR}/starship.existed")" == "backed_up" && -f "${BACKUP_DIR}/starship.toml.orig" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] RESTORE: ${STARSHIP_DEST}"
    else
      cp -p "${BACKUP_DIR}/starship.toml.orig" "${STARSHIP_DEST}"
      echo "RESTORED: ${STARSHIP_DEST}"
    fi
  elif [[ -f "${STARSHIP_DEST}" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] REMOVE: ${STARSHIP_DEST}"
    else
      rm -f "${STARSHIP_DEST}"
      echo "REMOVED: ${STARSHIP_DEST}"
    fi
  fi
fi

# 3. Remove custom Ptyxis palette
if [[ -f "${PALETTE_DEST}" ]]; then
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] REMOVE: ${PALETTE_DEST}"
  else
    rm -f "${PALETTE_DEST}"
    echo "REMOVED: ${PALETTE_DEST}"
  fi
fi

# 4. Restore Ptyxis settings & clean up dev profile node
if [[ -f "${BACKUP_DIR}/ptyxis-baseline.env" && -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  while IFS='=' read -r k v; do
    [[ -z "${k}" ]] && continue
    if [[ -z "${v}" ]]; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] RESET: org.gnome.Ptyxis.${k}"
      else
        gsettings reset org.gnome.Ptyxis "${k}"
        echo "RESET: org.gnome.Ptyxis.${k}"
      fi
    else
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] RESTORE: org.gnome.Ptyxis.${k} -> ${v}"
      else
        gsettings set org.gnome.Ptyxis "${k}" "${v}"
        echo "RESTORED: org.gnome.Ptyxis.${k} -> ${v}"
      fi
    fi
  done < "${BACKUP_DIR}/ptyxis-baseline.env"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] dconf reset -f /org/gnome/Ptyxis/Profiles/${DEV_UUID}/"
  else
    dconf reset -f "/org/gnome/Ptyxis/Profiles/${DEV_UUID}/"
    echo "CLEANED: Ptyxis dev profile ${DEV_UUID}"
  fi
fi

echo "Phase 11 rollback complete. Bash and installed packages preserved."
