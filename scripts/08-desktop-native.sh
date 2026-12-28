#!/usr/bin/env bash
# HellsKitchen OS — Phase 08: Native Desktop Transformation
# Design: HYBRID — GRAPHITE FOCUS + BLUE GLASS
# Strictly native GNOME 50 / GSettings only (zero third-party extensions,
# zero system theme edits, zero root/sudo execution, zero audio changes).
set -euo pipefail

DRY_RUN=0
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=1
  echo "[DRY-RUN] Previewing actions only — no settings or files will be modified."
fi

# Never execute desktop GSettings changes as root.
if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

# Ensure required tools exist.
for cmd in gsettings dconf fc-match; do
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    echo "ERROR: Required command not found: ${cmd}" >&2
    exit 1
  fi
done

# Ensure active user D-Bus session (needed for live gsettings/gnome-extensions).
if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run this inside your active GNOME Wayland session." >&2
  exit 1
fi

# Verify fonts are installed first (never auto-run sudo inside this script).
MISSING_FONTS=()
dpkg-query -W -f='${Status}\n' fonts-inter 2>/dev/null | grep -q 'install ok installed' || MISSING_FONTS+=("fonts-inter")
dpkg-query -W -f='${Status}\n' fonts-jetbrains-mono 2>/dev/null | grep -q 'install ok installed' || MISSING_FONTS+=("fonts-jetbrains-mono")
if [[ "${#MISSING_FONTS[@]}" -gt 0 ]]; then
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] WARN: Missing font packages: ${MISSING_FONTS[*]}"
  else
    echo "ERROR: Missing font packages: ${MISSING_FONTS[*]}" >&2
    echo "Install them first with:" >&2
    echo "  sudo apt install ${MISSING_FONTS[*]}" >&2
    exit 1
  fi
fi

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase08-latest-state.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
STATE_FILE="${BACKUP_DIR}/phase08-state-${STAMP}.tsv"
EXT_STATE_FILE="${BACKUP_DIR}/phase08-ding-${STAMP}.state"

# Track whether we already saved an initial pre-Phase-08 state (for idempotency).
SAVE_STATE=1
if [[ -f "${LATEST_PTR}" ]]; then
  EXISTING_STATE="$(cat "${LATEST_PTR}")"
  if [[ -f "${EXISTING_STATE}" ]]; then
    SAVE_STATE=0
    echo "INFO: Existing Phase 08 baseline state preserved: ${EXISTING_STATE}"
  fi
fi

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  mkdir -p "${BACKUP_DIR}"
  {
    echo "# HellsKitchen OS Phase 08 Pre-Change State (${STAMP})"
    echo "# Format: SCHEMA<TAB>KEY<TAB>MODE(EXPLICIT|UNSET)<TAB>ORIGINAL_VALUE"
  } > "${STATE_FILE}"
fi

# Helper: schema + key -> dconf path
dconf_path_for() {
  local schema="$1"
  local key="$2"
  local path
  path="/$(echo "${schema}" | tr '.' '/')/${key}"
  echo "${path}"
}

# Helper: record original value once (distinguishing EXPLICIT vs UNSET/default).
record_original() {
  local schema="$1"
  local key="$2"
  local path orig_dconf orig_gsettings
  if [[ "${DRY_RUN}" -eq 1 || "${SAVE_STATE}" -eq 0 ]]; then
    return 0
  fi
  if grep -qP "^\Q${schema}\E\t\Q${key}\E\t" "${STATE_FILE}" 2>/dev/null; then
    return 0
  fi
  path="$(dconf_path_for "${schema}" "${key}")"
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

# Helper: safely validate schema/key/writability and apply idempotently.
apply_key() {
  local schema="$1"
  local key="$2"
  local value="$3"
  local label="$4"

  if ! gsettings list-keys "${schema}" >/dev/null 2>&1; then
    UNSUPPORTED+=("${schema} (schema missing)")
    echo "WARN: Unsupported schema: ${schema}"
    return 0
  fi
  if ! gsettings list-keys "${schema}" | grep -qx "${key}"; then
    UNSUPPORTED+=("${schema}.${key} (key missing)")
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

echo "=== STEP 1: Typography (Inter + JetBrains Mono, preserve Noto Sans Bengali) ==="
apply_key "org.gnome.desktop.interface" "font-name" "'Inter 11'" "Interface font"
apply_key "org.gnome.desktop.interface" "document-font-name" "'Inter 11'" "Document font"
apply_key "org.gnome.desktop.interface" "monospace-font-name" "'JetBrains Mono 11'" "Monospace font"
apply_key "org.gnome.desktop.wm.preferences" "titlebar-uses-system-font" "false" "Custom titlebar font"
apply_key "org.gnome.desktop.wm.preferences" "titlebar-font" "'Inter Semi Bold 11'" "Window title font"

echo "=== STEP 2: Window Management (macOS-style Controls + Native Features) ==="
if [[ -f "${BACKUP_DIR}/phase19a-position-latest.path" ]]; then
  echo "OK (Phase 19A override active — preserving right-side button-layout ':minimize,maximize,close')"
else
  apply_key "org.gnome.desktop.wm.preferences" "button-layout" "'close,minimize,maximize:'" "Left window buttons"
fi
apply_key "org.gnome.mutter" "dynamic-workspaces" "true" "Dynamic workspaces"
apply_key "org.gnome.desktop.interface" "enable-animations" "true" "Smooth animations"

echo "=== STEP 3: Desktop Cleanup (Hide Icons Without Deleting Any Files) ==="
apply_key "org.gnome.shell.extensions.ding" "show-home" "false" "Hide desktop Home"
apply_key "org.gnome.shell.extensions.ding" "show-trash" "false" "Hide desktop Trash"
apply_key "org.gnome.shell.extensions.ding" "show-volumes" "false" "Hide desktop Volumes"
apply_key "org.gnome.shell.extensions.ding" "show-network-volumes" "false" "Hide desktop Network Volumes"
apply_key "org.gnome.shell.extensions.ding" "show-drop-place" "false" "Hide desktop drop hint"

if command -v gnome-extensions >/dev/null 2>&1; then
  if gnome-extensions list --enabled 2>/dev/null | grep -qx "ding@rastersoft.com"; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] DISABLE EXTENSION: ding@rastersoft.com"
    else
      if [[ "${SAVE_STATE}" -eq 1 ]]; then
        echo "enabled" > "${EXT_STATE_FILE}"
      fi
      gnome-extensions disable ding@rastersoft.com
      echo "APPLIED: Disabled ding@rastersoft.com (all Desktop files remain untouched)"
    fi
    CHANGES=$((CHANGES + 1))
  else
    if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
      echo "disabled" > "${EXT_STATE_FILE}"
    fi
    echo "OK (already disabled or inaccessible): ding@rastersoft.com"
  fi
fi

echo "=== STEP 4: Floating Ubuntu Dock (Reuse Built-in, Blue-Tinted Glass Pill) ==="
apply_key "org.gnome.shell.extensions.dash-to-dock" "dock-position" "'BOTTOM'" "Dock position"
apply_key "org.gnome.shell.extensions.dash-to-dock" "extend-height" "false" "Floating pill dock"
apply_key "org.gnome.shell.extensions.dash-to-dock" "always-center-icons" "true" "Center dock icons"
apply_key "org.gnome.shell.extensions.dash-to-dock" "dock-fixed" "false" "Disable fixed dock"
apply_key "org.gnome.shell.extensions.dash-to-dock" "autohide" "true" "Dock auto-hide"
apply_key "org.gnome.shell.extensions.dash-to-dock" "intellihide" "true" "Intelligent auto-hide"
apply_key "org.gnome.shell.extensions.dash-to-dock" "dash-max-icon-size" "40" "Dock icon size (40px)"
apply_key "org.gnome.shell.extensions.dash-to-dock" "custom-theme-shrink" "true" "Compact dock padding"
apply_key "org.gnome.shell.extensions.dash-to-dock" "transparency-mode" "'FIXED'" "Fixed dock transparency"
apply_key "org.gnome.shell.extensions.dash-to-dock" "background-opacity" "0.68" "Dock glass opacity"
apply_key "org.gnome.shell.extensions.dash-to-dock" "custom-background-color" "true" "Custom dock tint"
apply_key "org.gnome.shell.extensions.dash-to-dock" "background-color" "'#1c2434'" "Subtle blue-tinted dark glass"
apply_key "org.gnome.shell.extensions.dash-to-dock" "running-indicator-style" "'DOTS'" "Minimal dot indicators"
apply_key "org.gnome.shell.extensions.dash-to-dock" "custom-theme-customize-running-dots" "true" "Custom running dot color"
apply_key "org.gnome.shell.extensions.dash-to-dock" "custom-theme-running-dots-color" "'#64a8ff'" "Soft blue accent dot"
apply_key "org.gnome.shell.extensions.dash-to-dock" "show-mounts" "false" "Hide mounted drives"
apply_key "org.gnome.shell.extensions.dash-to-dock" "show-trash" "false" "Hide dock trash"
apply_key "org.gnome.shell.extensions.dash-to-dock" "multi-monitor" "false" "Avoid duplicate dual-monitor dock"

# Detect actual installed desktop IDs for proposed favorites (do NOT install missing apps).
CANDIDATE_FAVS=(
  "org.gnome.Nautilus.desktop"
  "firefox_firefox.desktop"
  "antigravity-app.desktop"
  "org.gnome.Ptyxis.desktop"
  "org.gnome.Settings.desktop"
)
DESKTOP_DIRS=(
  "/usr/share/applications"
  "/var/lib/snapd/desktop/applications"
  "${HOME}/.local/share/applications"
)
VALID_FAVS=()
for app_id in "${CANDIDATE_FAVS[@]}"; do
  for dir in "${DESKTOP_DIRS[@]}"; do
    if [[ -f "${dir}/${app_id}" ]]; then
      VALID_FAVS+=("'${app_id}'")
      break
    fi
  done
done

if [[ "${#VALID_FAVS[@]}" -gt 0 ]]; then
  FAVS_GVARIANT="["
  for idx in "${!VALID_FAVS[@]}"; do
    [[ "${idx}" -gt 0 ]] && FAVS_GVARIANT+=", "
    FAVS_GVARIANT+="${VALID_FAVS[${idx}]}"
  done
  FAVS_GVARIANT+="]"
  apply_key "org.gnome.shell" "favorite-apps" "${FAVS_GVARIANT}" "Dock favorite apps"
else
  echo "WARN: No candidate .desktop files detected; favorite-apps unchanged."
fi

echo "=== STEP 5: Top Panel (Minimal Native Indicators) ==="
apply_key "org.gnome.desktop.interface" "show-battery-percentage" "true" "Battery percentage"
apply_key "org.gnome.desktop.interface" "clock-show-weekday" "true" "Clock weekday"
apply_key "org.gnome.desktop.interface" "clock-show-date" "true" "Clock date"

echo "=== STEP 6: Appearance (Dark Mode + Closest Native Blue Accent) ==="
apply_key "org.gnome.desktop.interface" "color-scheme" "'prefer-dark'" "Dark mode"
apply_key "org.gnome.desktop.interface" "accent-color" "'blue'" "Native blue accent"

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  echo "${STATE_FILE}" > "${LATEST_PTR}"
  if [[ -f "${EXT_STATE_FILE}" ]]; then
    echo "${EXT_STATE_FILE}" > "${BACKUP_DIR}/phase08-latest-ding.path"
  fi
  echo "Saved rollback state: ${STATE_FILE}"
fi

echo ""
echo "=== SUMMARY ==="
echo "Changes applied/previewed : ${CHANGES}"
echo "Already compliant (skip)  : ${SKIPPED}"
echo "Unsupported/warned keys   : ${#UNSUPPORTED[@]}"
if [[ "${#UNSUPPORTED[@]}" -gt 0 ]]; then
  printf '  - %s\n' "${UNSUPPORTED[@]}"
fi
echo "Untouched by design       : wallpaper, audio, monitors.xml, GTK4/Libadwaita CSS, system themes, kernel/GRUB/UFW."
echo "Next: Run ./scripts/08-desktop-verify.sh to verify live settings."
