#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A.2 Read-Only Display & Window Management Verification
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Display Scaling (125% Built-in Target, Read-Only) ==="
MON_XML="${HOME}/.config/monitors.xml"
if [[ -r "${MON_XML}" ]]; then
  mapfile -t MON_LINES < <(python3 - "${MON_XML}" <<'PY'
import sys, xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
edp_found = False
for cfg in root.findall("configuration"):
    for m in cfg.findall("logicalmonitor"):
        spec = m.find("monitor/monitorspec")
        if spec is None:
            continue
        conn = spec.findtext("connector", "?")
        sc = float(m.findtext("scale", "1"))
        prim = m.findtext("primary", "no")
        if conn.startswith("eDP"):
            edp_found = True
            if abs(sc - 1.25) < 0.01:
                print(f"OK_EDP|{conn} scale={sc} (125%) primary={prim}")
            else:
                print(f"WARN_EDP|{conn} scale={sc} ({round(sc*100)}%, target 125%) primary={prim}")
        else:
            print(f"INFO_EXT|{conn} scale={sc} ({round(sc*100)}%) primary={prim}")
if not edp_found:
    print("WARN_NO_EDP|No eDP built-in monitor entry found in monitors.xml")
PY
)
  for line in "${MON_LINES[@]}"; do
    tag="${line%%|*}"
    msg="${line#*|}"
    case "${tag}" in
      OK_EDP)               ok "${msg}" ;;
      WARN_EDP|WARN_NO_EDP) warn "${msg}" ;;
      INFO_EXT)             echo "[INFO] External preserved: ${msg}" ;;
    esac
  done
else
  warn "${MON_XML} not accessible in this context (verify live scaling via GNOME Settings or 19-window-diagnostics.sh)."
fi

echo ""
echo "=== 2. Live Window Management & Invariants ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "DBUS_SESSION_BUS_ADDRESS unset — live GSettings checks skipped inside sandbox."
else
  check_gs() {
    local sc="$1" k="$2" exp="$3" label="$4"
    local act
    act="$(gsettings get "${sc}" "${k}" 2>/dev/null || echo 'ERROR')"
    if [[ "${act}" == "${exp}" ]]; then
      ok "${label} (${sc}.${k} = ${act})"
    else
      warn "${label} (${sc}.${k} = ${act}; expected ${exp})"
    fi
  }
  check_gs "org.gnome.mutter" "center-new-windows" "false" "Smart new-window placement"
  check_gs "org.gnome.mutter" "dynamic-workspaces" "true" "Dynamic workspaces preserved"
  check_gs "org.gnome.desktop.wm.preferences" "focus-mode" "'click'" "Click-to-focus preserved"
  check_gs "org.gnome.desktop.wm.preferences" "raise-on-click" "true" "Raise-on-click preserved"
  check_gs "org.gnome.desktop.wm.preferences" "auto-raise" "false" "No unwanted auto-raise"
  check_gs "org.gnome.desktop.wm.preferences" "button-layout" "':minimize,maximize,close'" "Phase 19A right-side buttons preserved"
  check_gs "org.gnome.desktop.interface" "enable-animations" "true" "Smooth animations preserved"
  check_gs "org.gnome.desktop.interface" "text-scaling-factor" "1.0" "text-scaling-factor untouched (1.0)"
  check_gs "org.gnome.shell.extensions.dash-to-dock" "click-action" "'minimize-or-previews'" "Dock click minimize-or-previews"
  check_gs "org.gnome.shell.extensions.dash-to-dock" "middle-click-action" "'launch'" "Middle-click new window preserved"
  check_gs "org.gnome.mutter" "edge-tiling" "false" "Native edge-tiling stays off (Tiling Assistant owns it)"
  check_gs "org.gnome.shell.extensions.tiling-assistant" "tiling-popup-all-workspace" "false" "Tiling popup scoped to current workspace"
  echo "[INFO] tiling-assistant.focus-hint = $(gsettings get org.gnome.shell.extensions.tiling-assistant focus-hint 2>/dev/null || echo 'N/A') (0=off, 3=static outline)"
  echo "[INFO] tiling-assistant.focus-hint-color = $(gsettings get org.gnome.shell.extensions.tiling-assistant focus-hint-color 2>/dev/null || echo 'N/A')"
  echo "[INFO] tiling-assistant.enable-raise-tile-group = $(gsettings get org.gnome.shell.extensions.tiling-assistant enable-raise-tile-group 2>/dev/null || echo 'N/A') (unchanged — investigate only if stacking issues persist)"

  echo ""
  echo "=== 3. Core Multitasking Shortcuts Preserved ==="
  for spec in \
    "org.gnome.shell.extensions.tiling-assistant|tile-left-half|<Super>Left" \
    "org.gnome.shell.extensions.tiling-assistant|tile-right-half|<Super>Right" \
    "org.gnome.shell.extensions.tiling-assistant|tile-maximize|<Super>Up" \
    "org.gnome.shell.extensions.tiling-assistant|restore-window|<Super>Down" \
    "org.gnome.desktop.wm.keybindings|minimize|<Super>h" \
    "org.gnome.desktop.wm.keybindings|close|<Alt>F4" \
    "org.gnome.desktop.wm.keybindings|move-to-monitor-left|<Super><Shift>Left" \
    "org.gnome.desktop.wm.keybindings|move-to-monitor-right|<Super><Shift>Right" \
    "org.gnome.desktop.wm.keybindings|switch-input-source|<Super>space"; do
    IFS='|' read -r sc k tok <<< "${spec}"
    val="$(gsettings get "${sc}" "${k}" 2>/dev/null || echo 'ERROR')"
    if echo "${val}" | grep -qiF "${tok}"; then
      ok "Shortcut ${tok} present (${sc}.${k})"
    else
      bad "Shortcut ${tok} MISSING (${sc}.${k} = ${val})"
    fi
  done
fi

echo ""
echo "=== 4. Phase 19A CSS Files Intact ==="
for ver in 3 4; do
  f="${HOME}/.config/gtk-${ver}.0/hellskitchen-window-controls.css"
  if [[ -f "${f}" ]]; then
    ok "GTK${ver} Phase 19A CSS present"
  else
    warn "GTK${ver} Phase 19A CSS not found at ${f}"
  fi
done

echo ""
echo "=== 5. Manual Confirmation Reminder ==="
echo "Automated verification checks settings ONLY — confirm live focus, overlapping, previews,"
echo "maximize/restore, 125% sharpness, and dual-monitor switching visually before closing Phase 19A.2."
echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
