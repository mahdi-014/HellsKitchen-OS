#!/usr/bin/env bash
# HellsKitchen OS 2.0 — Scoped & Full Rollback (TTY-safe!)
# Supports:
#   --scoped                 Revert ONLY v2-managed files & dconf keys (DEFAULT)
#   --full [backup_dir]      Restore complete pre-migration backup snapshot
#   --lockscreen-only        Instantly disable lockscreen blur & restore default wallpaper URI
#   --dry-run                Preview rollback without touching anything
#
# TTY Emergency Usage (Ctrl+Alt+F3):
#   bash ~/Ubuntu-Setup/scripts/rollback.sh --scoped
#   # Or emergency reset all user extensions:
#   dbus-run-session -- gsettings set org.gnome.shell disable-user-extensions true
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
XDG_STATE_HOME="${XDG_STATE_HOME:-${HOME}/.local/state}"
HK_STATE="${XDG_STATE_HOME}/hellskitchen-v2"
MANIFEST="${HK_STATE}/install-manifest.tsv"
DCONF_BASELINE="${HK_STATE}/pre-install-dconf.tsv"
GTK3_CSS="${XDG_CONFIG_HOME}/gtk-3.0/gtk.css"
GTK4_CSS="${XDG_CONFIG_HOME}/gtk-4.0/gtk.css"

MODE="scoped"
DRY_RUN=0
FULL_BACKUP=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --scoped) MODE="scoped" ;;
    --full)
      MODE="full"
      if [[ -n "${2:-}" && "${2}" != --* ]]; then
        FULL_BACKUP="$2"
        shift
      fi
      ;;
    --lockscreen-only) MODE="lockscreen" ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "ERROR: Unknown option '$1'" >&2; exit 1 ;;
  esac
  shift
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run rollback.sh as root or with sudo." >&2
  exit 1
fi

run_bus() {
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    "$@"
  elif command -v dbus-run-session >/dev/null 2>&1; then
    dbus-run-session -- "$@"
  else
    "$@"
  fi
}

ext_uuid_for_schema() {
  case "$1" in
    org.gnome.shell.extensions.blur-my-shell*) echo "blur-my-shell@aunetx" ;;
    org.gnome.shell.extensions.tilingshell*)   echo "tilingshell@ferrarodomenico.com" ;;
    org.gnome.shell.extensions.user-theme*)    echo "user-theme@gnome-shell-extensions.gcampax.github.com" ;;
    *) echo "" ;;
  esac
}

gs_cmd_for_schema() {
  local schema="$1"
  shift
  local ext_uuid dir
  ext_uuid="$(ext_uuid_for_schema "${schema}")"
  if [[ -n "${ext_uuid}" ]]; then
    for dir in "${XDG_DATA_HOME}/gnome-shell/extensions/${ext_uuid}/schemas" \
               "/usr/share/gnome-shell/extensions/${ext_uuid}/schemas"; do
      if [[ -f "${dir}/gschemas.compiled" ]]; then
        run_bus gsettings --schemadir "${dir}" "$@"
        return $?
      fi
    done
  fi
  run_bus gsettings "$@"
}

restore_dconf_tsv() {
  local file="$1"
  [[ -f "${file}" ]] || return 0
  local line schema key state value path
  while IFS= read -r line || [[ -n "${line}" ]]; do
    [[ -z "${line}" || "${line}" == \#* ]] && continue
    IFS=$'\t' read -r schema key state value <<< "${line}"
    [[ -z "${schema}" || -z "${key}" ]] && continue
    path="/$(echo "${schema}" | tr '.' '/')/${key}"
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] DCONF ${state}: ${schema}.${key} -> ${value}"
    elif [[ "${state}" == "UNSET" ]]; then
      gs_cmd_for_schema "${schema}" reset "${schema}" "${key}" 2>/dev/null || run_bus dconf reset "${path}" 2>/dev/null || true
    else
      gs_cmd_for_schema "${schema}" set "${schema}" "${key}" "${value}" 2>/dev/null || run_bus dconf write "${path}" "${value}" 2>/dev/null || true
    fi
  done < "${file}"
}

if [[ "${MODE}" == "lockscreen" ]]; then
  echo "=== HellsKitchen OS 2.0 — Lockscreen-Only Safe Revert ==="
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] Disable blur-my-shell.lockscreen.blur"
    echo "[DRY-RUN] Reset org.gnome.desktop.screensaver.picture-uri"
  else
    gs_cmd_for_schema org.gnome.shell.extensions.blur-my-shell.lockscreen set org.gnome.shell.extensions.blur-my-shell.lockscreen blur false 2>/dev/null || true
    run_bus gsettings reset org.gnome.desktop.screensaver picture-uri 2>/dev/null || true
    echo "[OK] Lockscreen blur disabled and screensaver wallpaper reset."
  fi
  exit 0
fi

if [[ "${MODE}" == "scoped" ]]; then
  echo "=== HellsKitchen OS 2.0 — Scoped Rollback ==="

  # 1. Restore hk-mode pre-mode baseline first (if present)
  if [[ -f "${HK_STATE}/pre-mode-state.tsv" ]]; then
    echo "--- Restoring pre-mode visual settings ---"
    restore_dconf_tsv "${HK_STATE}/pre-mode-state.tsv"
  fi

  # 2. Restore pre-install dconf baseline
  if [[ -f "${DCONF_BASELINE}" ]]; then
    echo "--- Restoring pre-install dconf baseline ---"
    restore_dconf_tsv "${DCONF_BASELINE}"
  fi

  # 3. Remove managed GTK3/GTK4 import & settings.ini files only if created by hk-theme
  for gtk_css in "${GTK3_CSS}" "${GTK4_CSS}" "${XDG_CONFIG_HOME}/gtk-3.0/settings.ini" "${XDG_CONFIG_HOME}/gtk-4.0/settings.ini"; do
    if [[ -f "${gtk_css}" ]] && grep -qE "hellskitchen-v2-managed" "${gtk_css}"; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] REMOVE managed file: ${gtk_css}"
      else
        rm -f "${gtk_css}"
        echo "[OK] Removed managed file: ${gtk_css}"
      fi
    fi
  done

  # 3b. Stop & remove hk-theme-watch.service if present
  WATCH_UNIT="${XDG_CONFIG_HOME}/systemd/user/hk-theme-watch.service"
  if [[ -f "${WATCH_UNIT}" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] Disable & remove ${WATCH_UNIT}"
    else
      systemctl --user disable --now hk-theme-watch.service 2>/dev/null || true
      rm -f "${WATCH_UNIT}"
      systemctl --user daemon-reload 2>/dev/null || true
      echo "[OK] Removed ${WATCH_UNIT}"
    fi
  fi

  # 4. Revert every file recorded in install-manifest.tsv (reverse order)
  if [[ -f "${MANIFEST}" ]]; then
    echo "--- Reverting installed files from manifest ---"
    local_lines="$(tac "${MANIFEST}" 2>/dev/null || awk '{a[NR]=$0} END {for(i=NR;i>=1;i--) print a[i]}' "${MANIFEST}")"
    while IFS= read -r line || [[ -n "${line}" ]]; do
      [[ -z "${line}" || "${line}" == \#* ]] && continue
      IFS=$'\t' read -r kind dst bak <<< "${line}"
      [[ -z "${dst}" ]] && continue
      if [[ "${kind}" == "CREATED" ]]; then
        if [[ "${DRY_RUN}" -eq 1 ]]; then
          echo "[DRY-RUN] REMOVE: ${dst}"
        else
          rm -f "${dst}"
          # Clean empty parent directories created under known v2 roots only
          parent="$(dirname "${dst}")"
          case "${parent}" in
            */hellskitchen-v2*|*/HellsKitchen-Glass-*|*/HellsKitchen-Icons-*) rmdir -p --ignore-fail-on-non-empty "${parent}" 2>/dev/null || true ;;
          esac
          echo "[OK] Removed: ${dst}"
        fi
      elif [[ "${kind}" == "REPLACED" && -n "${bak}" && -e "${bak}" ]]; then
        if [[ "${DRY_RUN}" -eq 1 ]]; then
          echo "[DRY-RUN] RESTORE: ${dst} <- ${bak}"
        else
          mkdir -p "$(dirname "${dst}")"
          cp -a "${bak}" "${dst}"
          echo "[OK] Restored: ${dst}"
        fi
      fi
    done <<< "${local_lines}"
  else
    echo "[INFO] No install manifest found at ${MANIFEST}."
  fi

  if [[ "${DRY_RUN}" -eq 0 ]]; then
    rm -f "${HK_STATE}/current-mode" "${HK_STATE}/current-theme" "${HK_STATE}/install.env"
    echo "[DONE] Scoped rollback complete. Unrelated user files preserved."
  fi
  exit 0
fi

# FULL pre-migration backup recovery
if [[ -z "${FULL_BACKUP}" ]]; then
  PTR="${REPO_ROOT}/backups/v2-pre-migration-latest.path"
  if [[ -f "${PTR}" ]]; then
    FULL_BACKUP="$(cat "${PTR}")"
  fi
fi

if [[ -z "${FULL_BACKUP}" || ! -d "${FULL_BACKUP}" ]]; then
  echo "ERROR: Full backup directory not found. Pass --full <path>." >&2
  exit 1
fi

echo "=== HellsKitchen OS 2.0 — Full Pre-Migration Recovery ==="
echo "Backup source: ${FULL_BACKUP}"

if [[ -f "${FULL_BACKUP}/SHA256SUMS" ]]; then
  (cd "${FULL_BACKUP}" && sha256sum -c SHA256SUMS --quiet)
  echo "[PASS] Backup SHA-256 checksums verified"
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would restore targeted dconf dumps from ${FULL_BACKUP}/dconf/"
  echo "[DRY-RUN] Would restore backed-up files from ${FULL_BACKUP}/files/home/ -> ${HOME}/"
  exit 0
fi

# Restore targeted GNOME dconf paths (avoids overwriting unrelated app dconf state!)
for ini in \
  org_gnome_desktop_interface.ini \
  org_gnome_desktop_wm_preferences.ini \
  org_gnome_desktop_background.ini \
  org_gnome_desktop_screensaver.ini \
  org_gnome_shell.ini; do
  fpath="${FULL_BACKUP}/dconf/${ini}"
  [[ -s "${fpath}" ]] || continue
  dpath="/$(echo "${ini%.ini}" | tr '_' '/')/"
  run_bus dconf load "${dpath}" < "${fpath}"
  echo "[OK] dconf restored: ${dpath}"
done

# Restore key config directories from backup (leaving unrelated user data intact)
if [[ -d "${FULL_BACKUP}/files/home" ]]; then
  cp -a "${FULL_BACKUP}/files/home/." "${HOME}/"
  echo "[OK] Restored backed-up config files to ${HOME}/"
fi

echo "[DONE] Full pre-migration recovery complete. Log out and back in for full reload."
