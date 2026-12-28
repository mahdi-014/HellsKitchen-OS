#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A Read-Only Verification
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. GNOME Button Layout ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "DBUS_SESSION_BUS_ADDRESS unset — live button-layout check skipped inside sandbox."
else
  CUR="$(gsettings get org.gnome.desktop.wm.preferences button-layout)"
  [[ "${CUR}" == "':minimize,maximize,close'" ]] \
    && ok "button-layout = ${CUR} (Yellow -> Green -> Red on RIGHT)" \
    || bad "button-layout = ${CUR} (expected ':minimize,maximize,close')"
fi

echo ""
echo "=== 2. User-Level Managed GTK3 & GTK4 CSS ==="
MARK_START="/* >>> HellsKitchen Phase 19A Window Controls >>> */"
for ver in 3 4; do
  dir="${HOME}/.config/gtk-${ver}.0"
  managed="${dir}/hellskitchen-window-controls.css"
  gtkcss="${dir}/gtk.css"
  if [[ -f "${managed}" ]]; then
    ok "GTK${ver} managed CSS exists: ${managed}"
    python3 - "${managed}" <<'PY' >/dev/null 2>&1 && ok "GTK${ver} CSS brace balance valid" || bad "GTK${ver} CSS syntax invalid"
import re, sys
c = re.sub(r"/\*.*?\*/", "", open(sys.argv[1]).read(), flags=re.S)
assert c.count("{") > 0 and c.count("{") == c.count("}")
PY
    grep -q '#FEBC2E' "${managed}" && grep -q '#28C840' "${managed}" && grep -q '#FF5F57' "${managed}" \
      && ok "GTK${ver} palette intact (#FEBC2E, #28C840, #FF5F57)" \
      || bad "GTK${ver} missing expected traffic-light colors"
  else
    bad "GTK${ver} managed CSS missing: ${managed}"
  fi
  if [[ -f "${gtkcss}" ]]; then
    cnt="$(grep -cF "${MARK_START}" "${gtkcss}" || true)"
    [[ "${cnt}" -eq 1 ]] && ok "GTK${ver} gtk.css has exactly 1 managed import" || bad "GTK${ver} gtk.css managed import count = ${cnt}"
  else
    bad "GTK${ver} gtk.css missing"
  fi
done

echo ""
echo "=== 3. Visual Verification Reminder ==="
echo "Automated checks verify config & syntax ONLY — visually confirm round dots, hover symbols,"
echo "inactive backdrop dimming & maximized spacing in Nautilus, Ptyxis, Settings, Text Editor!"

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
