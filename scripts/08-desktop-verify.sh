#!/usr/bin/env bash
# HellsKitchen OS — Phase 08 Read-Only Verification
set -uo pipefail

PASS=0
FAIL=0
WARN=0

check_pkg() {
  local pkg="$1"
  if dpkg-query -W -f='${Status}\n' "${pkg}" 2>/dev/null | grep -q 'install ok installed'; then
    echo "[PASS] Package installed: ${pkg}"
    PASS=$((PASS + 1))
  else
    echo "[FAIL] Package missing: ${pkg}"
    FAIL=$((FAIL + 1))
  fi
}

check_font() {
  local query="$1"
  local expect="$2"
  local out
  out="$(fc-match "${query}" 2>/dev/null || echo "ERROR")"
  if echo "${out}" | grep -qi "${expect}"; then
    echo "[PASS] fc-match '${query}' -> ${out}"
    PASS=$((PASS + 1))
  else
    echo "[FAIL] fc-match '${query}' -> ${out} (expected '${expect}')"
    FAIL=$((FAIL + 1))
  fi
}

check_gsetting() {
  local schema="$1"
  local key="$2"
  local expect="$3"
  local actual
  actual="$(gsettings get "${schema}" "${key}" 2>/dev/null || echo "ERROR")"
  if [[ "${actual}" == "${expect}" ]]; then
    echo "[PASS] ${schema}.${key} = ${actual}"
    PASS=$((PASS + 1))
  else
    echo "[FAIL] ${schema}.${key} = ${actual} (expected ${expect})"
    FAIL=$((FAIL + 1))
  fi
}

echo "=== 1. Font Packages ==="
check_pkg "fonts-inter"
check_pkg "fonts-jetbrains-mono"

echo ""
echo "=== 2. Font Resolution (fc-match) ==="
check_font "Inter" "Inter"
check_font "Inter:weight=semibold" "Inter"
check_font "JetBrains Mono" "JetBrainsMono"
check_font "Noto Sans Bengali" "NotoSansBengali\|Noto Sans Bengali"

echo ""
echo "=== 3. Live GSettings Verification ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "[WARN] DBUS_SESSION_BUS_ADDRESS unset — run inside active GNOME session for live GSettings verification."
  WARN=$((WARN + 1))
else
  check_gsetting "org.gnome.desktop.interface" "font-name" "'Inter 11'"
  check_gsetting "org.gnome.desktop.interface" "document-font-name" "'Inter 11'"
  check_gsetting "org.gnome.desktop.interface" "monospace-font-name" "'JetBrains Mono 11'"
  check_gsetting "org.gnome.desktop.wm.preferences" "titlebar-uses-system-font" "false"
  check_gsetting "org.gnome.desktop.wm.preferences" "titlebar-font" "'Inter Semi Bold 11'"
  actual_bl="$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null || echo 'ERROR')"
  if [[ "${actual_bl}" == "':minimize,maximize,close'" ]]; then
    echo "[PASS] org.gnome.desktop.wm.preferences.button-layout = ${actual_bl} (intentional Phase 19A override)"
    PASS=$((PASS + 1))
  elif [[ "${actual_bl}" == "'close,minimize,maximize:'" ]]; then
    echo "[PASS] org.gnome.desktop.wm.preferences.button-layout = ${actual_bl} (original Phase 08 layout)"
    PASS=$((PASS + 1))
  else
    echo "[FAIL] org.gnome.desktop.wm.preferences.button-layout = ${actual_bl} (expected Phase 19A ':minimize,maximize,close' or Phase 08 'close,minimize,maximize:')"
    FAIL=$((FAIL + 1))
  fi
  check_gsetting "org.gnome.mutter" "dynamic-workspaces" "true"
  check_gsetting "org.gnome.desktop.interface" "enable-animations" "true"
  check_gsetting "org.gnome.desktop.interface" "color-scheme" "'prefer-dark'"
  check_gsetting "org.gnome.desktop.interface" "accent-color" "'blue'"
  check_gsetting "org.gnome.desktop.interface" "show-battery-percentage" "true"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "dock-position" "'BOTTOM'"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "extend-height" "false"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "always-center-icons" "true"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "dock-fixed" "false"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "autohide" "true"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "intellihide" "true"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "dash-max-icon-size" "40"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "transparency-mode" "'FIXED'"
  actual_op="$(gsettings get org.gnome.shell.extensions.dash-to-dock background-opacity 2>/dev/null || echo 'ERROR')"
  if awk -v a="${actual_op}" 'BEGIN { exit !(a >= 0.67 && a <= 0.69) }' 2>/dev/null; then
    echo "[PASS] org.gnome.shell.extensions.dash-to-dock.background-opacity = ${actual_op}"
    PASS=$((PASS + 1))
  else
    echo "[FAIL] org.gnome.shell.extensions.dash-to-dock.background-opacity = ${actual_op} (expected ~0.68)"
    FAIL=$((FAIL + 1))
  fi
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "custom-background-color" "true"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "background-color" "'#1c2434'"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "running-indicator-style" "'DOTS'"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "custom-theme-running-dots-color" "'#64a8ff'"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "show-mounts" "false"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "show-trash" "false"
  check_gsetting "org.gnome.shell.extensions.dash-to-dock" "multi-monitor" "false"
  echo "[INFO] favorite-apps = $(gsettings get org.gnome.shell favorite-apps)"
  echo "[INFO] text-scaling-factor = $(gsettings get org.gnome.desktop.interface text-scaling-factor)"
  if gnome-extensions list --enabled 2>/dev/null | grep -qx "ding@rastersoft.com"; then
    echo "[FAIL] ding@rastersoft.com is still enabled"
    FAIL=$((FAIL + 1))
  else
    echo "[PASS] ding@rastersoft.com is disabled"
    PASS=$((PASS + 1))
  fi
fi

echo ""
echo "=== 4. Preservation Sanity Checks ==="
echo "[INFO] Active wallpaper URI: $(gsettings get org.gnome.desktop.background picture-uri-dark 2>/dev/null || echo 'unverified')"
if [[ -f "${HOME}/.config/monitors.xml" ]]; then
  echo "[PASS] monitors.xml preserved"
  PASS=$((PASS + 1))
else
  echo "[WARN] monitors.xml not accessible in this environment"
  WARN=$((WARN + 1))
fi

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
