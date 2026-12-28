#!/usr/bin/env bash
# HellsKitchen OS — Phase 19D Native Touchpad Optimization (Non-Root)
# Configures org.gnome.desktop.peripherals.touchpad ONLY.
# NEVER modifies external mouse, display scaling, window controls, audio, shortcuts, or drivers.
# NEVER disables send-events (keeps simultaneous touchpad + mouse usage!).
#
# Default: read-only dry-run preview. Explicit --apply required.
# Base recommended settings:
#   tap-to-click=true, tap-and-drag=true, two-finger-scrolling-enabled=true,
#   edge-scrolling-enabled=false, disable-while-typing=true, click-method='fingers',
#   accel-profile='adaptive', send-events='enabled'
#
# Independent optional preferences (NOT silently reversed!):
#   --natural-scroll       Set natural-scroll = true
#   --traditional-scroll   Set natural-scroll = false
#   --speed <val>          Set touchpad pointer speed (-1.0 to 1.0)
#   --drag-lock            Set tap-and-drag-lock = true
#   --no-drag-lock         Set tap-and-drag-lock = false
set -euo pipefail

DO_APPLY=0
OPT_NATURAL=""
OPT_SPEED=""
OPT_DRAGLOCK=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --apply)              DO_APPLY=1; shift ;;
    --dry-run)            DO_APPLY=0; shift ;;
    --natural-scroll)     OPT_NATURAL="true"; shift ;;
    --traditional-scroll) OPT_NATURAL="false"; shift ;;
    --speed)              OPT_SPEED="${2:-}"; shift 2 ;;
    --drag-lock)          OPT_DRAGLOCK="true"; shift ;;
    --no-drag-lock)       OPT_DRAGLOCK="false"; shift ;;
    -h|--help)            sed -n '2,18p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -n "${OPT_SPEED}" ]]; then
  python3 - "${OPT_SPEED}" <<'PY'
import sys
v = float(sys.argv[1])
if not (-1.0 <= v <= 1.0):
    raise SystemExit(f"ERROR: --speed must be between -1.0 and 1.0 (got {v})")
PY
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "[PREVIEW/DRY-RUN] Zero changes will be made. Pass --apply to configure touchpad."
fi

if [[ "${DO_APPLY}" -eq 1 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside your active GNOME Wayland session." >&2
  exit 1
fi

SCHEMA="org.gnome.desktop.peripherals.touchpad"
REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="${BACKUP_ROOT}/phase19d-touchpad-${STAMP}.tsv"
PTR="${BACKUP_ROOT}/phase19d-touchpad-latest.path"

SETTINGS=(
  "tap-to-click|true|Single-finger tap to click"
  "tap-and-drag|true|Tap and drag"
  "two-finger-scrolling-enabled|true|Two-finger smooth scrolling"
  "edge-scrolling-enabled|false|Disable legacy edge scrolling"
  "disable-while-typing|true|Disable touchpad while typing (palm protection)"
  "click-method|'fingers'|Two-finger right-click anywhere on clickpad"
  "accel-profile|'adaptive'|Adaptive pointer precision"
  "send-events|'enabled'|Keep touchpad & external mouse active together"
)

[[ -n "${OPT_NATURAL}" ]] && SETTINGS+=("natural-scroll|${OPT_NATURAL}|Natural scrolling (explicit user choice)")
[[ -n "${OPT_SPEED}" ]] && SETTINGS+=("speed|${OPT_SPEED}|Pointer sensitivity (explicit user choice)")
[[ -n "${OPT_DRAGLOCK}" ]] && SETTINGS+=("tap-and-drag-lock|${OPT_DRAGLOCK}|Tap-and-drag lock (explicit user choice)")

CHANGES=0
SKIPPED=0

echo ""
echo "=== Phase 19D Native Touchpad Configuration ==="
[[ -z "${OPT_NATURAL}" ]] && echo "  [INFO] natural-scroll left unchanged (use --natural-scroll or --traditional-scroll to change)."
[[ -z "${OPT_SPEED}" ]]   && echo "  [INFO] speed left unchanged (use --speed -1.0..1.0 to adjust)."

for item in "${SETTINGS[@]}"; do
  IFS='|' read -r key val label <<< "${item}"
  if ! gsettings list-keys "${SCHEMA}" 2>/dev/null | grep -qx "${key}"; then
    echo "  [SKIP] ${label}: key '${key}' unsupported"
    continue
  fi
  if [[ "$(gsettings writable "${SCHEMA}" "${key}" 2>/dev/null || echo 'false')" != "true" ]]; then
    echo "  [SKIP] ${label}: key '${key}' not writable"
    continue
  fi
  range="$(gsettings range "${SCHEMA}" "${key}" 2>/dev/null || true)"
  if echo "${range}" | grep -q "^enum"; then
    uq="${val#\'}"; uq="${uq%\'}"
    if ! echo "${range}" | grep -q "'${uq}'"; then
      echo "  [SKIP] ${label}: value ${val} not allowed"
      continue
    fi
  fi
  cur="$(gsettings get "${SCHEMA}" "${key}" 2>/dev/null || echo '')"
  if [[ "${cur}" == "${val}" ]]; then
    echo "  [OK] Already set: ${label} (${key} = ${cur})"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi
  if [[ "${DO_APPLY}" -eq 0 ]]; then
    echo "  [DRY-RUN] ${label}: ${key}: ${cur} -> ${val}"
    CHANGES=$((CHANGES + 1))
    continue
  fi
  if [[ ! -f "${PTR}" ]]; then
    mkdir -p "${BACKUP_ROOT}"
    echo "# HellsKitchen Phase 19D Touchpad Backup (${STAMP})" > "${BACKUP_FILE}"
    echo "${BACKUP_FILE}" > "${PTR}"
  fi
  SF="$(cat "${PTR}")"
  if ! grep -qP "^\Q${SCHEMA}\E\t\Q${key}\E\t" "${SF}" 2>/dev/null; then
    path="/$(echo "${SCHEMA}" | tr '.' '/')/${key}"
    orig_dconf="$(dconf read "${path}" 2>/dev/null || true)"
    if [[ -z "${orig_dconf}" ]]; then
      printf '%s\t%s\tUNSET\t%s\n' "${SCHEMA}" "${key}" "${cur}" >> "${SF}"
    else
      printf '%s\t%s\tEXPLICIT\t%s\n' "${SCHEMA}" "${key}" "${orig_dconf}" >> "${SF}"
    fi
  fi
  gsettings set "${SCHEMA}" "${key}" "${val}"
  echo "  [APPLIED] ${label}: ${key}: ${cur} -> ${val}"
  CHANGES=$((CHANGES + 1))
done

echo ""
echo "SUMMARY: Changes=${CHANGES} AlreadyCompliant=${SKIPPED}"
echo "Untouched: external mouse, display scaling, window controls, Dock, focus indicator, shortcuts, Bangla, audio."
echo "Note: Physical multitouch gestures must be verified manually on your laptop touchpad."
