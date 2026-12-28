#!/usr/bin/env bash
# HellsKitchen OS — Phase 10 Read-Only Verification
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

has_binding() {
  local schema="$1" key="$2" needle="$3" label="$4" val
  val="$(gsettings get "${schema}" "${key}" 2>/dev/null || echo 'ERROR')"
  if python3 - "${val}" "${needle}" <<'PY'
import ast, sys
raw, target = sys.argv[1].strip(), sys.argv[2].lower()
if raw.startswith("@as") or raw == "ERROR":
    sys.exit(1)
try:
    items = ast.literal_eval(raw)
except Exception:
    sys.exit(1)
sys.exit(0 if any(str(x).lower() == target for x in items if x) else 1)
PY
  then
    ok "${label}: ${val}"
  else
    bad "${label}: missing '${needle}' (actual: ${val})"
  fi
}

echo "=== 1. Live Session Check ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "DBUS_SESSION_BUS_ADDRESS unset — run inside your active GNOME session for live verification."
  echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
  exit 0
fi

echo "=== 2. Productivity Shortcuts ==="
has_binding "org.gnome.settings-daemon.plugins.media-keys" "terminal" "<Super>Return" "Super+Enter -> Ptyxis"
has_binding "org.gnome.settings-daemon.plugins.media-keys" "home" "<Super>e" "Super+E -> Files"
has_binding "org.gnome.settings-daemon.plugins.media-keys" "www" "<Super>b" "Super+B -> Browser"
has_binding "org.gnome.desktop.wm.keybindings" "minimize" "<Super>h" "Super+H -> Minimize"
has_binding "org.gnome.shell.keybindings" "show-screenshot-ui" "<Super><Shift>s" "Super+Shift+S -> Screenshot UI"

CUSTOM_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-antigravity/"
CUSTOM_SCHEMA="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${CUSTOM_PATH}"
if gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings | grep -q "${CUSTOM_PATH}"; then
  ag_b="$(gsettings get "${CUSTOM_SCHEMA}" binding)"
  ag_c="$(gsettings get "${CUSTOM_SCHEMA}" command)"
  [[ "${ag_b}" == "'<Super><Shift>a'" ]] && ok "Super+Shift+A -> Antigravity (${ag_c})" || bad "Antigravity binding mismatch: ${ag_b}"
else
  bad "Antigravity custom shortcut not registered"
fi

# Super+Q expected conflict check (informational WARN when safely skipped)
if gsettings get org.gnome.shell.extensions.dash-to-dock shortcut | grep -qi '<Super>q'; then
  warn "Super+Q safely skipped (reserved by Ubuntu Dock overlay; Alt+F4 preserved for close)."
else
  has_binding "org.gnome.desktop.wm.keybindings" "close" "<Super>q" "Super+Q -> Close Window"
fi

echo ""
echo "=== 3. Preserved Alternate & Core Bindings ==="
has_binding "org.gnome.settings-daemon.plugins.media-keys" "terminal" "<Primary><Alt>t" "Preserved Ctrl+Alt+T"
has_binding "org.gnome.desktop.wm.keybindings" "close" "<Alt>F4" "Preserved Alt+F4"
has_binding "org.gnome.shell.keybindings" "show-screenshot-ui" "Print" "Preserved Print"
has_binding "org.gnome.desktop.wm.keybindings" "switch-input-source" "<Super>space" "Preserved Super+Space"
has_binding "org.gnome.settings-daemon.plugins.media-keys" "screensaver" "<Super>l" "Preserved Super+L"
has_binding "org.gnome.desktop.wm.keybindings" "switch-applications" "<Super>Tab" "Preserved Super+Tab"
has_binding "org.gnome.shell.keybindings" "toggle-application-view" "<Super>a" "Preserved Super+A"
has_binding "org.gnome.shell.extensions.tiling-assistant" "tile-left-half" "<Super>Left" "Preserved Super+Left tiling"
has_binding "org.gnome.shell.extensions.tiling-assistant" "tile-right-half" "<Super>Right" "Preserved Super+Right tiling"

echo ""
echo "=== 4. Dual Monitor & Native Search Invariants ==="
[[ "$(gsettings get org.gnome.mutter dynamic-workspaces)" == "true" ]] && ok "Dynamic workspaces enabled" || bad "Dynamic workspaces disabled"
echo "[INFO] Search sort-order: $(gsettings get org.gnome.desktop.search-providers sort-order)"
echo "[INFO] Move monitor L/R : $(gsettings get org.gnome.desktop.wm.keybindings move-to-monitor-left) / $(gsettings get org.gnome.desktop.wm.keybindings move-to-monitor-right)"
[[ -f "${HOME}/.config/monitors.xml" ]] && ok "monitors.xml preserved" || warn "monitors.xml absent"

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
