#!/usr/bin/env bash
# HellsKitchen OS — Phase 09A: Visual Assets & Ubuntu Dock Refinement
# Configures: Papirus-Dark icons, Bibata-Modern-Ice cursor (24px),
# and refined Ubuntu Dock (42px, rounded, subtle blue-grey glass pill).
# Preserves wallpaper, dual monitors, audio, favorites, and all Phase 08 settings.
# NEVER run as root/sudo. Does NOT touch blur or system theme files.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Previewing Phase 09A (Visual Assets & Dock Refinement) — no changes written."
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

for cmd in gsettings dconf; do
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    echo "ERROR: Missing required command: ${cmd}" >&2
    exit 1
  fi
done

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside your active GNOME Wayland session." >&2
  exit 1
fi

# Verify official packages are installed (do not auto-run sudo).
MISSING_PKGS=()
dpkg-query -W -f='${Status}\n' papirus-icon-theme 2>/dev/null | grep -q 'install ok installed' || MISSING_PKGS+=("papirus-icon-theme")
dpkg-query -W -f='${Status}\n' bibata-cursor-theme 2>/dev/null | grep -q 'install ok installed' || MISSING_PKGS+=("bibata-cursor-theme")

if [[ "${#MISSING_PKGS[@]}" -gt 0 ]]; then
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] WARN: Not yet installed: ${MISSING_PKGS[*]}"
  else
    echo "ERROR: Missing packages: ${MISSING_PKGS[*]}" >&2
    echo "Install them first with:" >&2
    echo "  sudo apt install ${MISSING_PKGS[*]}" >&2
    exit 1
  fi
fi

# Helper: locate actual installed icon/cursor theme directory.
theme_exists() {
  local name="$1"
  local kind="$2" # index.theme or cursors
  for base in "/usr/share/icons" "${HOME}/.local/share/icons" "${HOME}/.icons"; do
    if [[ "${kind}" == "cursors" && -d "${base}/${name}/cursors" ]]; then
      echo "${base}/${name}"
      return 0
    elif [[ "${kind}" == "index.theme" && -f "${base}/${name}/index.theme" ]]; then
      echo "${base}/${name}"
      return 0
    fi
  done
  return 1
}

ICON_THEME="Papirus-Dark"
CURSOR_THEME="Bibata-Modern-Ice"

ICON_DIR="$(theme_exists "${ICON_THEME}" "index.theme" || true)"
CURSOR_DIR="$(theme_exists "${CURSOR_THEME}" "cursors" || true)"

if [[ "${DRY_RUN}" -eq 0 ]]; then
  if [[ -z "${ICON_DIR}" ]]; then
    echo "ERROR: Icon theme '${ICON_THEME}' not found in icon search paths." >&2
    exit 1
  fi
  if [[ -z "${CURSOR_DIR}" ]]; then
    echo "ERROR: Cursor theme '${CURSOR_THEME}' not found in cursor search paths." >&2
    echo "Available Bibata themes:" >&2
    find /usr/share/icons "${HOME}/.local/share/icons" "${HOME}/.icons" -maxdepth 2 -iname '*bibata*' 2>/dev/null || true
    exit 1
  fi
  echo "Verified icon theme   : ${ICON_DIR}"
  echo "Verified cursor theme : ${CURSOR_DIR}"
fi

# State backup (idempotent — preserves original pre-Phase-09A state).
BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase09-assets-latest.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
STATE_FILE="${BACKUP_DIR}/phase09-assets-state-${STAMP}.tsv"

SAVE_STATE=1
if [[ -f "${LATEST_PTR}" ]]; then
  EXISTING_STATE="$(cat "${LATEST_PTR}")"
  if [[ -f "${EXISTING_STATE}" ]]; then
    SAVE_STATE=0
    echo "INFO: Existing Phase 09A rollback state preserved: ${EXISTING_STATE}"
  fi
fi

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  mkdir -p "${BACKUP_DIR}"
  {
    echo "# HellsKitchen OS Phase 09A Pre-Change State (${STAMP})"
    echo "# Format: SCHEMA<TAB>KEY<TAB>MODE(EXPLICIT|UNSET)<TAB>ORIGINAL_VALUE"
  } > "${STATE_FILE}"
fi

record_original() {
  local schema="$1" key="$2" path orig_dconf orig_gsettings
  if [[ "${DRY_RUN}" -eq 1 || "${SAVE_STATE}" -eq 0 ]]; then
    return 0
  fi
  if grep -qP "^\Q${schema}\E\t\Q${key}\E\t" "${STATE_FILE}" 2>/dev/null; then
    return 0
  fi
  path="/$(echo "${schema}" | tr '.' '/')/${key}"
  orig_dconf="$(dconf read "${path}" 2>/dev/null || true)"
  if [[ -z "${orig_dconf}" ]]; then
    orig_gsettings="$(gsettings get "${schema}" "${key}" 2>/dev/null || echo "")"
    printf '%s\t%s\tUNSET\t%s\n' "${schema}" "${key}" "${orig_gsettings}" >> "${STATE_FILE}"
  else
    printf '%s\t%s\tEXPLICIT\t%s\n' "${schema}" "${key}" "${orig_dconf}" >> "${STATE_FILE}"
  fi
}

CHANGES=0
SKIPPED=0
UNSUPPORTED=()

apply_key() {
  local schema="$1" key="$2" value="$3" label="$4"
  if ! gsettings list-keys "${schema}" >/dev/null 2>&1; then
    UNSUPPORTED+=("${schema} (missing)")
    echo "WARN: Unsupported schema: ${schema}"
    return 0
  fi
  if ! gsettings list-keys "${schema}" | grep -qx "${key}"; then
    UNSUPPORTED+=("${schema}.${key} (missing)")
    echo "WARN: Unsupported key: ${schema}.${key}"
    return 0
  fi
  local writable current
  writable="$(gsettings writable "${schema}" "${key}" 2>/dev/null || echo "false")"
  if [[ "${writable}" != "true" ]]; then
    UNSUPPORTED+=("${schema}.${key} (not writable)")
    echo "WARN: Not writable: ${schema}.${key}"
    return 0
  fi
  current="$(gsettings get "${schema}" "${key}" 2>/dev/null || echo "")"
  if [[ "${current}" == "${value}" ]]; then
    echo "OK (already set): ${label} -> ${value}"
    SKIPPED=$((SKIPPED + 1))
    return 0
  fi
  record_original "${schema}" "${key}"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] SET: ${label} (${schema}.${key}): ${current} -> ${value}"
  else
    gsettings set "${schema}" "${key}" "${value}"
    echo "APPLIED: ${label} (${schema}.${key}): ${current} -> ${value}"
  fi
  CHANGES=$((CHANGES + 1))
}

echo "=== STEP 1: Icon Theme (Papirus-Dark) ==="
apply_key "org.gnome.desktop.interface" "icon-theme" "'${ICON_THEME}'" "Icon theme"

echo "=== STEP 2: Cursor Theme (Bibata-Modern-Ice, 24px) ==="
apply_key "org.gnome.desktop.interface" "cursor-theme" "'${CURSOR_THEME}'" "Cursor theme"
apply_key "org.gnome.desktop.interface" "cursor-size" "24" "Cursor size (24px)"

echo "=== STEP 3: Ubuntu Dock Refinement (Native Only, Zero CSS Patching) ==="
apply_key "org.gnome.shell.extensions.dash-to-dock" "dash-max-icon-size" "42" "Dock icon size (42px)"
apply_key "org.gnome.shell.extensions.dash-to-dock" "force-straight-corner" "false" "Rounded dock corners"
apply_key "org.gnome.shell.extensions.dash-to-dock" "custom-theme-shrink" "true" "Compact balanced dock padding"
apply_key "org.gnome.shell.extensions.dash-to-dock" "transparency-mode" "'FIXED'" "Fixed dock transparency"
apply_key "org.gnome.shell.extensions.dash-to-dock" "background-opacity" "0.64" "Refined dock glass opacity"
apply_key "org.gnome.shell.extensions.dash-to-dock" "custom-background-color" "true" "Custom dock tint enabled"
apply_key "org.gnome.shell.extensions.dash-to-dock" "background-color" "'#1c2434'" "Subtle blue-grey tint"
apply_key "org.gnome.shell.extensions.dash-to-dock" "running-indicator-style" "'DOTS'" "Minimal dot indicators"
apply_key "org.gnome.shell.extensions.dash-to-dock" "running-indicator-dominant-color" "false" "Keep uniform blue dot"
apply_key "org.gnome.shell.extensions.dash-to-dock" "custom-theme-customize-running-dots" "true" "Custom dot color enabled"
apply_key "org.gnome.shell.extensions.dash-to-dock" "custom-theme-running-dots-color" "'#64a8ff'" "Soft blue running dot"
apply_key "org.gnome.shell.extensions.dash-to-dock" "custom-theme-running-dots-border-width" "0" "Clean borderless dot"

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  echo "${STATE_FILE}" > "${LATEST_PTR}"
  echo "Saved rollback state: ${STATE_FILE}"
fi

echo ""
echo "=== NOTES ON UNSUPPORTED NATIVE UBUNTU DOCK FEATURES ==="
echo "  - Custom bottom margin offset: not exposed via ubuntu-dock GSettings (theme CSS only -> skipped)."
echo "  - Custom icon-to-icon spacing: not exposed via ubuntu-dock GSettings (theme CSS only -> skipped)."
echo "  - Custom numeric border-radius: only boolean force-straight-corner=false is supported."
echo "  - Blue folder tint (papirus-folders): not in Ubuntu 26.04 APT -> optional future user-level asset."
echo ""
echo "SUMMARY: Changes=${CHANGES} Skipped=${SKIPPED} Unsupported=${#UNSUPPORTED[@]}"
echo "Preserved untouched: wallpaper, dual monitors, audio, dock favorites, Phase 08 fonts & window controls."
