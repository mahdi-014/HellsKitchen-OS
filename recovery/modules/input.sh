#!/usr/bin/env bash
# HellsKitchen OS Recovery Module — Native Touchpad Preferences
# Preserves external mouse, natural-scroll direction, and speed!
set -euo pipefail

DO_APPLY=0
[[ "${1:-}" == "--apply" ]] && DO_APPLY=1

echo "[input] Mode: $([[ "${DO_APPLY}" -eq 1 ]] && echo 'APPLY' || echo 'DRY-RUN')"
if [[ "${DO_APPLY}" -eq 1 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside active GNOME Wayland session." >&2
  exit 1
fi

SC="org.gnome.desktop.peripherals.touchpad"
for spec in \
  "tap-to-click|true|Tap to click" \
  "tap-and-drag|true|Tap and drag" \
  "two-finger-scrolling-enabled|true|Two-finger scroll" \
  "edge-scrolling-enabled|false|Disable edge scroll" \
  "disable-while-typing|true|Disable while typing" \
  "click-method|'fingers'|Two-finger right-click" \
  "accel-profile|'adaptive'|Adaptive acceleration" \
  "send-events|'enabled'|Keep touchpad & mouse active together"; do
  IFS='|' read -r k v label <<< "${spec}"
  if ! gsettings list-keys "${SC}" 2>/dev/null | grep -qx "${k}"; then
    echo "  [SKIP] ${label}: unsupported"
    continue
  fi
  cur="$(gsettings get "${SC}" "${k}" 2>/dev/null || echo '')"
  if [[ "${cur}" == "${v}" ]]; then
    echo "  [OK] ${label}: ${cur}"
  elif [[ "${DO_APPLY}" -eq 0 ]]; then
    echo "  [DRY-RUN] ${label}: ${k}: ${cur} -> ${v}"
  else
    gsettings set "${SC}" "${k}" "${v}"
    echo "  [APPLIED] ${label}: ${k}: ${cur} -> ${v}"
  fi
done
echo "[input] Untouched: natural-scroll, speed, external mouse."
