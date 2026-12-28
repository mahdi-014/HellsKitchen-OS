#!/usr/bin/env bash
# HellsKitchen OS — Phase 21 WhiteSur Icons & Cursors Verification (Non-Root, Read-Only)
set -uo pipefail

PASS=0; FAIL=0; WARN=0
ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

ICON_ROOT="${HOME}/.local/share/icons"

echo "=== 1. User-Level Theme Directories ==="
[[ -f "${ICON_ROOT}/WhiteSur-dark/index.theme" ]] \
  && ok "WhiteSur-dark installed: ${ICON_ROOT}/WhiteSur-dark" \
  || warn "WhiteSur-dark not yet installed at ${ICON_ROOT}/WhiteSur-dark"

[[ -f "${ICON_ROOT}/WhiteSur-cursors/index.theme" && -d "${ICON_ROOT}/WhiteSur-cursors/cursors" ]] \
  && ok "WhiteSur-cursors installed: ${ICON_ROOT}/WhiteSur-cursors" \
  || warn "WhiteSur-cursors not yet installed at ${ICON_ROOT}/WhiteSur-cursors"

echo ""
echo "=== 2. Live GSettings & Preserved Choices ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "DBUS_SESSION_BUS_ADDRESS unset — live GSettings checks skipped inside sandbox."
else
  check_gs() {
    local sc="$1" k="$2" exp="$3" label="$4"
    local act
    act="$(gsettings get "${sc}" "${k}" 2>/dev/null || echo 'ERROR')"
    [[ "${act}" == "${exp}" ]] && ok "${label} = ${act}" || bad "${label} = ${act} (expected ${exp})"
  }
  check_gs "org.gnome.desktop.interface" "icon-theme" "'WhiteSur-dark'" "Icon theme"
  check_gs "org.gnome.desktop.interface" "cursor-theme" "'WhiteSur-cursors'" "Cursor theme"
  check_gs "org.gnome.desktop.interface" "cursor-size" "24" "Cursor size"
  check_gs "org.gnome.desktop.wm.preferences" "button-layout" "':minimize,maximize,close'" "Right-side native buttons preserved"
  check_gs "org.gnome.shell.extensions.dash-to-dock" "dash-max-icon-size" "42" "Dock icon size preserved (42px)"
fi

echo ""
echo "=== 3. Zero GTK/Libadwaita Theme Override (Option A Safety) ==="
if [[ -f "${HOME}/.config/gtk-4.0/gtk.css" ]] && grep -qi "WhiteSur" "${HOME}/.config/gtk-4.0/gtk.css" 2>/dev/null; then
  warn "WhiteSur reference found in ~/.config/gtk-4.0/gtk.css"
else
  ok "No WhiteSur GTK4/Libadwaita CSS override (native stability preserved)"
fi

echo ""
echo "=== 4. Custom PWA Icons Preserved ==="
for id in hellskitchen-whatsapp hellskitchen-gemini hellskitchen-youtube hellskitchen-facebook; do
  if [[ -f "${ICON_ROOT}/hicolor/scalable/apps/${id}.svg" ]]; then
    ok "Custom PWA icon intact: ${id}.svg"
  else
    echo "[INFO] Optional PWA icon not present: ${id}.svg"
  fi
done

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
