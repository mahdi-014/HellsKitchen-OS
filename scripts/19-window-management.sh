#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A.2 Targeted Window Management Improvements
# DEFAULT: Read-only dry-run preview. NEVER runs as root/sudo.
# Applies ONLY conservative, schema-validated, reversible UX fixes when explicitly requested.
#
# Component flags (combine freely; if none given with --apply, runs --all-safe):
#   --smart-placement   org.gnome.mutter center-new-windows = false
#                       (Mutter places new windows smartly to reduce dead-center overlap)
#   --dock-preview      dash-to-dock click-action = 'minimize-or-previews'
#                       (Windows-like single-window minimize/restore; previews for multi-window)
#                       Original diagnostic baseline recorded: 'focus-or-appspread'
#   --tiling-popup      tiling-assistant tiling-popup-all-workspace = false
#                       (stops pulling windows from other workspaces into snap popups)
#   --all-safe          All 3 conservative improvements above
#
# Execution flags:
#   --apply             Actually apply selected changes (with timestamped backup)
#   --dry-run           Preview only (default)
#
# Explicitly NEVER touches: monitors.xml, display scaling, experimental-features,
# button-layout, GTK CSS, keybindings, extension enabled/disabled state, Blur my Shell,
# wallpaper, audio, firewall, or system themes.
set -euo pipefail

DO_APPLY=0
DO_SMART=0
DO_DOCK=0
DO_TILING=0
ANY_COMPONENT=0

for arg in "$@"; do
  case "${arg}" in
    --apply)           DO_APPLY=1 ;;
    --dry-run)         DO_APPLY=0 ;;
    --smart-placement) DO_SMART=1; ANY_COMPONENT=1 ;;
    --dock-preview)    DO_DOCK=1; ANY_COMPONENT=1 ;;
    --tiling-popup)    DO_TILING=1; ANY_COMPONENT=1 ;;
    --all-safe)        DO_SMART=1; DO_DOCK=1; DO_TILING=1; ANY_COMPONENT=1 ;;
    -h|--help)
      sed -n '2,21p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ "${ANY_COMPONENT}" -eq 0 ]]; then
  DO_SMART=1; DO_DOCK=1; DO_TILING=1
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "[PREVIEW/DRY-RUN] Zero changes will be made. Pass --apply after reviewing diagnostics."
fi

if [[ "${DO_APPLY}" -eq 1 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside your active GNOME Wayland session." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/phase19a2-${STAMP}"

CHANGES=0
SKIPPED=0
UNSUPPORTED=0

apply_checked() {
  local component="$1" schema="$2" key="$3" value="$4" label="$5"

  # 1. Verify schema & key exist
  if ! gsettings list-keys "${schema}" >/dev/null 2>&1; then
    echo "[SKIP] ${label}: schema '${schema}' absent"
    UNSUPPORTED=$((UNSUPPORTED + 1))
    return 0
  fi
  if ! gsettings list-keys "${schema}" | grep -qx "${key}"; then
    echo "[SKIP] ${label}: key '${key}' absent in ${schema}"
    UNSUPPORTED=$((UNSUPPORTED + 1))
    return 0
  fi

  # 2. Verify writable
  local writable
  writable="$(gsettings writable "${schema}" "${key}" 2>/dev/null || echo 'false')"
  if [[ "${writable}" != "true" ]]; then
    echo "[SKIP] ${label}: ${schema}.${key} is not writable"
    UNSUPPORTED=$((UNSUPPORTED + 1))
    return 0
  fi

  # 3. Validate enum values where applicable
  local range
  range="$(gsettings range "${schema}" "${key}" 2>/dev/null || true)"
  if echo "${range}" | grep -q "^enum"; then
    local unquoted="${value#\'}"
    unquoted="${unquoted%\'}"
    if ! echo "${range}" | grep -q "'${unquoted}'"; then
      echo "[SKIP] ${label}: value ${value} not in schema enum (${range//$'\n'/ })"
      UNSUPPORTED=$((UNSUPPORTED + 1))
      return 0
    fi
  fi

  local current
  current="$(gsettings get "${schema}" "${key}" 2>/dev/null || echo '')"
  if [[ "${current}" == "${value}" ]]; then
    echo "[OK] Already set: ${label} (${schema}.${key} = ${value})"
    SKIPPED=$((SKIPPED + 1))
    return 0
  fi

  if [[ "${DO_APPLY}" -eq 0 ]]; then
    echo "[DRY-RUN] ${label}: ${schema}.${key}: ${current} -> ${value}"
    CHANGES=$((CHANGES + 1))
    return 0
  fi

  # Save initial pre-Phase-19A.2 state once per component for exact rollback
  local ptr="${BACKUP_ROOT}/phase19a2-${component}-latest.path"
  if [[ ! -f "${ptr}" ]]; then
    mkdir -p "${BACKUP_DIR}"
    local state_file="${BACKUP_DIR}/${component}.tsv"
    local dconf_path="/$(echo "${schema}" | tr '.' '/')/${key}"
    local orig_dconf
    orig_dconf="$(dconf read "${dconf_path}" 2>/dev/null || true)"
    if [[ -z "${orig_dconf}" ]]; then
      printf '%s\t%s\tUNSET\t%s\n' "${schema}" "${key}" "${current}" > "${state_file}"
    else
      printf '%s\t%s\tEXPLICIT\t%s\n' "${schema}" "${key}" "${orig_dconf}" > "${state_file}"
    fi
    echo "${state_file}" > "${ptr}"
    echo "  Backup saved: ${state_file}"
  fi

  gsettings set "${schema}" "${key}" "${value}"
  echo "[APPLIED] ${label}: ${schema}.${key}: ${current} -> ${value}"
  CHANGES=$((CHANGES + 1))
}

echo ""
echo "=== Phase 19A.2 Conservative Window Management ==="

if [[ "${DO_SMART}" -eq 1 ]]; then
  apply_checked "smart-placement" \
    "org.gnome.mutter" "center-new-windows" "false" \
    "Smart non-overlapping new window placement"
fi

if [[ "${DO_DOCK}" -eq 1 ]]; then
  apply_checked "dock-preview" \
    "org.gnome.shell.extensions.dash-to-dock" "click-action" "'minimize-or-previews'" \
    "Dock click toggles minimize/restore (1 win) or previews (multi-win)"
fi

if [[ "${DO_TILING}" -eq 1 ]]; then
  apply_checked "tiling-popup" \
    "org.gnome.shell.extensions.tiling-assistant" "tiling-popup-all-workspace" "false" \
    "Limit Tiling Assistant popup to current workspace"
fi

echo ""
echo "SUMMARY: Changes=${CHANGES} AlreadyCompliant=${SKIPPED} SkippedUnsupported=${UNSUPPORTED}"
echo "Untouched: monitors.xml, scaling, experimental-features, button-layout, GTK CSS, shortcuts, Blur my Shell."
if [[ "${DO_APPLY}" -eq 1 ]]; then
  echo "Note: Do NOT claim usability issues are fixed until confirmed visually on the live desktop."
  echo "Next: /home/mahdi/Ubuntu-Setup/scripts/19-window-management-verify.sh"
fi
