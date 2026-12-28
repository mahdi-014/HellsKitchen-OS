#!/usr/bin/env bash
# HellsKitchen OS — Phase 09 Read-Only Verification
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

check_pkg() {
  if dpkg-query -W -f='${Status}\n' "$1" 2>/dev/null | grep -q 'install ok installed'; then
    ok "Package installed: $1"
  else
    bad "Package missing: $1"
  fi
}

check_gs() {
  local schema="$1" key="$2" expect="$3" actual
  actual="$(gsettings get "${schema}" "${key}" 2>/dev/null || echo 'ERROR')"
  if [[ "${actual}" == "${expect}" ]]; then
    ok "${schema}.${key} = ${actual}"
  else
    bad "${schema}.${key} = ${actual} (expected ${expect})"
  fi
}

echo "=== 1. Packages & Installed Theme Directories ==="
check_pkg "papirus-icon-theme"
check_pkg "bibata-cursor-theme"
[[ -f /usr/share/icons/Papirus-Dark/index.theme ]] && ok "Dir exists: /usr/share/icons/Papirus-Dark" || bad "Missing: /usr/share/icons/Papirus-Dark"
[[ -d /usr/share/icons/Bibata-Modern-Ice/cursors ]] && ok "Dir exists: /usr/share/icons/Bibata-Modern-Ice/cursors" || bad "Missing: /usr/share/icons/Bibata-Modern-Ice/cursors"

echo ""
echo "=== 2. Live Visual Settings ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "DBUS_SESSION_BUS_ADDRESS unset — run inside active GNOME session for live GSettings checks."
else
  check_gs "org.gnome.desktop.interface" "icon-theme" "'Papirus-Dark'"
  check_gs "org.gnome.desktop.interface" "cursor-theme" "'Bibata-Modern-Ice'"
  check_gs "org.gnome.desktop.interface" "cursor-size" "24"
  check_gs "org.gnome.shell.extensions.dash-to-dock" "dash-max-icon-size" "42"
  check_gs "org.gnome.shell.extensions.dash-to-dock" "force-straight-corner" "false"
  check_gs "org.gnome.shell.extensions.dash-to-dock" "intellihide" "true"
  check_gs "org.gnome.shell.extensions.dash-to-dock" "custom-background-color" "true"
  check_gs "org.gnome.shell.extensions.dash-to-dock" "background-color" "'#1c2434'"
  actual_op="$(gsettings get org.gnome.shell.extensions.dash-to-dock background-opacity 2>/dev/null || echo 'ERROR')"
  if awk -v a="${actual_op}" 'BEGIN { exit !(a >= 0.63 && a <= 0.65) }' 2>/dev/null; then
    ok "dash-to-dock.background-opacity = ${actual_op}"
  else
    bad "dash-to-dock.background-opacity = ${actual_op} (expected ~0.64)"
  fi
  check_gs "org.gnome.shell.extensions.dash-to-dock" "custom-theme-running-dots-color" "'#64a8ff'"

  echo ""
  echo "=== 3. Phase 08 Invariants Preserved ==="
  check_gs "org.gnome.desktop.interface" "font-name" "'Inter 11'"
  check_gs "org.gnome.desktop.interface" "monospace-font-name" "'JetBrains Mono 11'"
  actual_bl="$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null || echo 'ERROR')"
  if [[ "${actual_bl}" == "':minimize,maximize,close'" ]]; then
    ok "org.gnome.desktop.wm.preferences.button-layout = ${actual_bl} (intentional Phase 19A override)"
  elif [[ "${actual_bl}" == "'close,minimize,maximize:'" ]]; then
    ok "org.gnome.desktop.wm.preferences.button-layout = ${actual_bl} (original Phase 08 layout)"
  else
    bad "org.gnome.desktop.wm.preferences.button-layout = ${actual_bl} (expected Phase 19A ':minimize,maximize,close' or Phase 08 'close,minimize,maximize:')"
  fi
  check_gs "org.gnome.desktop.interface" "color-scheme" "'prefer-dark'"
  check_gs "org.gnome.desktop.interface" "show-battery-percentage" "true"
  echo "[INFO] favorite-apps = $(gsettings get org.gnome.shell favorite-apps)"
  echo "[INFO] wallpaper-dark = $(gsettings get org.gnome.desktop.background picture-uri-dark)"

  echo ""
  echo "=== 4. Blur my Shell Status ==="
  EXT_UUID="blur-my-shell@aunetx"
  EXT_DIR=""
  for c in "${HOME}/.local/share/gnome-shell/extensions/${EXT_UUID}" "/usr/share/gnome-shell/extensions/${EXT_UUID}"; do
    [[ -d "${c}" ]] && EXT_DIR="${c}" && break
  done
  if [[ -z "${EXT_DIR}" ]]; then
    warn "Blur my Shell not installed (native transparency active — valid safe fallback)."
  else
    GS_ARGS=()
    [[ -f "${EXT_DIR}/schemas/gschemas.compiled" ]] && GS_ARGS=(--schemadir "${EXT_DIR}/schemas")
    if gnome-extensions list --enabled 2>/dev/null | grep -qx "${EXT_UUID}"; then
      ok "Blur my Shell enabled"
    else
      warn "Blur my Shell installed but disabled"
    fi
    for check in \
      "org.gnome.shell.extensions.blur-my-shell.panel blur true" \
      "org.gnome.shell.extensions.blur-my-shell.panel static-blur true" \
      "org.gnome.shell.extensions.blur-my-shell.dash-to-dock blur true" \
      "org.gnome.shell.extensions.blur-my-shell.dash-to-dock static-blur true" \
      "org.gnome.shell.extensions.blur-my-shell.applications blur false" \
      "org.gnome.shell.extensions.blur-my-shell.lockscreen blur false" \
      "org.gnome.shell.extensions.blur-my-shell.screenshot blur false"; do
      read -r sc ky ex <<< "${check}"
      if gsettings "${GS_ARGS[@]}" list-keys "${sc}" 2>/dev/null | grep -qx "${ky}"; then
        val="$(gsettings "${GS_ARGS[@]}" get "${sc}" "${ky}" 2>/dev/null || echo 'ERROR')"
        [[ "${val}" == "${ex}" ]] && ok "${sc}.${ky} = ${val}" || bad "${sc}.${ky} = ${val} (expected ${ex})"
      fi
    done
  fi

  echo ""
  echo "=== 5. Lightweight Runtime Check ==="
  echo "[INFO] gnome-shell RSS (KB): $(ps -C gnome-shell -o rss= 2>/dev/null | xargs || echo 'N/A')"
  if command -v journalctl >/dev/null 2>&1; then
    errs="$(journalctl --user -b --no-pager 2>/dev/null | grep -ciE 'blur-my-shell.*(error|exception)|JS ERROR' || true)"
    echo "[INFO] User session JS/blur error lines: ${errs}"
  fi
fi

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
