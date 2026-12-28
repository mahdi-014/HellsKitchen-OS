#!/usr/bin/env bash
# HellsKitchen OS — Phase 19D Read-Only Input Verification (Non-Root)
set -uo pipefail

PASS=0; FAIL=0; WARN=0
ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Touchpad Configuration ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "DBUS_SESSION_BUS_ADDRESS unset — live GSettings checks skipped inside sandbox."
else
  check_tp() {
    local k="$1" exp="$2" label="$3"
    local act
    act="$(gsettings get org.gnome.desktop.peripherals.touchpad "${k}" 2>/dev/null || echo 'ERROR')"
    [[ "${act}" == "${exp}" ]] && ok "${label} (${k} = ${act})" || warn "${label} (${k} = ${act}; expected ${exp})"
  }
  check_tp "tap-to-click" "true" "Tap to click"
  check_tp "tap-and-drag" "true" "Tap and drag"
  check_tp "two-finger-scrolling-enabled" "true" "Two-finger scroll"
  check_tp "edge-scrolling-enabled" "false" "Edge scroll disabled"
  check_tp "disable-while-typing" "true" "Disable while typing (palm protection)"
  check_tp "click-method" "'fingers'" "Two-finger right-click"
  check_tp "accel-profile" "'adaptive'" "Adaptive pointer precision"
  # Never accept disabled pointing device!
  SE="$(gsettings get org.gnome.desktop.peripherals.touchpad send-events 2>/dev/null || echo 'ERROR')"
  [[ "${SE}" == "'enabled'" ]] && ok "Touchpad enabled alongside external mouse (${SE})" || bad "Touchpad send-events = ${SE} (expected 'enabled')"

  echo "[INFO] natural-scroll = $(gsettings get org.gnome.desktop.peripherals.touchpad natural-scroll) (user preference)"
  echo "[INFO] speed          = $(gsettings get org.gnome.desktop.peripherals.touchpad speed) (user preference)"

  echo ""
  echo "=== 2. External Mouse Preserved (Read-Only Info) ==="
  echo "[INFO] mouse.natural-scroll = $(gsettings get org.gnome.desktop.peripherals.mouse natural-scroll)"
  echo "[INFO] mouse.speed          = $(gsettings get org.gnome.desktop.peripherals.mouse speed)"
  echo "[INFO] mouse.accel-profile  = $(gsettings get org.gnome.desktop.peripherals.mouse accel-profile)"

  echo ""
  echo "=== 3. Desktop & Productivity Invariants Preserved ==="
  BL="$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null || echo '')"
  [[ "${BL}" == "':minimize,maximize,close'" ]] && ok "Native right-side controls preserved: ${BL}" || warn "button-layout = ${BL}"
  SI="$(gsettings get org.gnome.desktop.wm.keybindings switch-input-source 2>/dev/null || echo '')"
  echo "${SI}" | grep -qi "space" && ok "Super+Space language switching preserved" || warn "switch-input-source = ${SI}"
fi

echo ""
echo "=== 4. Manual Physical Gesture Verification Reminder ==="
echo "Automated checks verify GSettings ONLY — physically test 2-finger scroll/right-click,"
echo "3-finger swipe up/down/left/right, drag-and-drop & typing palm rejection on the touchpad!"
echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
