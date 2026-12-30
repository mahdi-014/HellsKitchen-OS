#!/usr/bin/env bash
# HellsKitchen OS 2.0 — Verification & Regression Suite (Read-Only)
# Checks preserved features, v2 assets, Blur My Shell v81 schema validity,
# display refresh rates, keybindings, services, and journal JS errors.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
BIN_DIR="${HK_BIN_DIR:-${HOME}/.local/bin}"

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== HellsKitchen OS 2.0 Verification ==="

# 1. Core OS & Wayland invariants
if [[ "${XDG_SESSION_TYPE:-}" == "wayland" ]]; then ok "Wayland session active"; else warn "Session type: ${XDG_SESSION_TYPE:-unknown}"; fi
ok "Kernel: $(uname -r)"
MGLRU="$(cat /sys/kernel/mm/lru_gen/enabled 2>/dev/null || echo missing)"
[[ "${MGLRU}" == "0x0007" ]] && ok "MGLRU active (${MGLRU})" || warn "MGLRU=${MGLRU}"
IWL="$(cat /sys/module/iwlmvm/parameters/power_scheme 2>/dev/null || echo missing)"
[[ "${IWL}" == "1" ]] && ok "Wi-Fi iwlmvm power_scheme=1" || warn "iwlmvm power_scheme=${IWL}"

# 2. Preserved extensions & services (either ubuntu-dock or hk-topbar-apps serves as active app bar)
ENABLED="$(gnome-extensions list --enabled 2>/dev/null || true)"
GS_ENABLED_CFG="$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null || echo '[]')"
if echo "${ENABLED}" | grep -qx "ubuntu-dock@ubuntu.com"; then
  ok "App bar active: ubuntu-dock@ubuntu.com"
elif echo "${ENABLED}" | grep -qx "hk-topbar-apps@local"; then
  ok "App bar active: hk-topbar-apps@local (ubuntu-dock disabled cleanly)"
elif echo "${GS_ENABLED_CFG}" | grep -q "hk-topbar-apps@local"; then
  warn "hk-topbar-apps@local queued in enabled-extensions — log out/in once to activate"
else
  bad "Neither ubuntu-dock@ubuntu.com nor hk-topbar-apps@local is enabled"
fi

for ext in \
  "blur-my-shell@aunetx" \
  "tilingshell@ferrarodomenico.com" \
  "hk-placement@local" \
  "clipboard-history@manouchehr"; do
  echo "${ENABLED}" | grep -qx "${ext}" && ok "Extension preserved & enabled: ${ext}" || bad "Extension missing/disabled: ${ext}"
done

if systemctl --user is-active --quiet hk-display-switch.service 2>/dev/null; then
  ok "hk-display-switch.service active"
else
  warn "hk-display-switch.service not active in this context"
fi

# 3. Window controls & keybindings preservation
BL="$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null || echo '')"
[[ "${BL}" == "':minimize,maximize,close'" ]] && ok "Window controls right-side (${BL})" || bad "Unexpected button-layout: ${BL}"

KB="$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings 2>/dev/null || echo '')"
for tag in hellskitchen-antigravity hellskitchen-antigravity-ide hellskitchen-chatgpt hellskitchen-gemini hellskitchen-github hellskitchen-obsidian hellskitchen-whatsapp hellskitchen-telegram hellskitchen-localsend hk-flameshot; do
  echo "${KB}" | grep -q "${tag}" && ok "Custom keybinding preserved: ${tag}" || bad "Missing custom keybinding: ${tag}"
done

SRC="$(gsettings get org.gnome.desktop.input-sources sources 2>/dev/null || echo '')"
echo "${SRC}" | grep -q "ibus-avro" && ok "IBus Avro Bangla input preserved" || bad "ibus-avro missing from input-sources"

# 4. Monitors (100 Hz HDMI-2 + 60 Hz eDP-1 preserved)
if [[ -f "${XDG_CONFIG_HOME}/monitors.xml" ]]; then
  grep -q '100\.' "${XDG_CONFIG_HOME}/monitors.xml" && ok "monitors.xml preserves 100 Hz external display" || warn "100 Hz mode not found in monitors.xml"
  grep -q '60\.' "${XDG_CONFIG_HOME}/monitors.xml" && ok "monitors.xml preserves 60 Hz internal display" || warn "60 Hz mode not found in monitors.xml"
fi

# 5. System services
for svc in NetworkManager power-profiles-daemon ufw; do
  systemctl is-active --quiet "${svc}" 2>/dev/null && ok "Service active: ${svc}" || warn "Service check skipped/inactive: ${svc}"
done

# 6. v2 assets & utilities
for f in \
  "${BIN_DIR}/hk-mode" \
  "${BIN_DIR}/hk-theme" \
  "${XDG_DATA_HOME}/themes/HellsKitchen-Glass-Dark/gnome-shell/gnome-shell.css" \
  "${XDG_DATA_HOME}/themes/HellsKitchen-Glass-Light/gnome-shell/gnome-shell.css" \
  "${XDG_DATA_HOME}/icons/HellsKitchen-Icons-Dark/index.theme" \
  "${XDG_DATA_HOME}/icons/HellsKitchen-Icons-Light/index.theme"; do
  [[ -e "${f}" ]] && ok "v2 installed: ${f}" || warn "v2 not yet installed: ${f}"
done

# 6b. Icon resolution check (zero missing icons across visible launchers)
if command -v python3 >/dev/null 2>&1 && [[ -e "${XDG_DATA_HOME}/icons/HellsKitchen-Icons-Dark/index.theme" ]]; then
  MISSING_ICONS="$(python3 - <<'PY' 2>/dev/null || echo "?"
import configparser, os
from pathlib import Path
import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk
home = Path.home()
seen = {}
for d in (home / ".local/share/applications", Path("/var/lib/snapd/desktop/applications"), Path("/usr/share/applications")):
    if not d.is_dir(): continue
    for f in sorted(d.glob("*.desktop")):
        if f.name in seen: continue
        cp = configparser.ConfigParser(interpolation=None, strict=False)
        try: cp.read(f, encoding="utf-8")
        except Exception: continue
        if not cp.has_section("Desktop Entry"): continue
        s = cp["Desktop Entry"]
        if s.get("Type") != "Application" or s.get("Hidden","").lower()=="true" or s.get("NoDisplay","").lower()=="true":
            continue
        seen[f.name] = (s.get("Name",""), s.get("Icon",""))
it = Gtk.IconTheme.get_default()
missing = []
for fn, (nm, ic) in seen.items():
    if not ic:
        missing.append(f"{nm}(empty)")
    elif os.path.isabs(ic):
        if not Path(ic).exists(): missing.append(f"{nm}(broken-path)")
    elif not it.lookup_icon(ic, 64, Gtk.IconLookupFlags.FORCE_SIZE):
        missing.append(f"{nm}({ic})")
print(",".join(missing) if missing else "NONE")
PY
)"
  if [[ "${MISSING_ICONS}" == "NONE" ]]; then
    ok "All visible application icons resolve cleanly (0 missing)"
  else
    warn "Unresolved icons: ${MISSING_ICONS}"
  fi
fi

USER_THEME_UUID="user-theme@gnome-shell-extensions.gcampax.github.com"
GS_ENABLED_LIST="$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null || echo '[]')"
if echo "${GS_ENABLED_LIST}" | grep -q "${USER_THEME_UUID}"; then
  if echo "${ENABLED}" | grep -qx "${USER_THEME_UUID}"; then
    ok "user-theme extension active in live GNOME Shell"
  else
    warn "user-theme queued in enabled-extensions — log out/in once to load in live shell"
  fi
else
  warn "user-theme extension not enabled yet"
fi

# 7. Validate profile files against actual Blur My Shell v81 schema (if present)
BMS_SCHEMA_DIR="${XDG_DATA_HOME}/gnome-shell/extensions/blur-my-shell@aunetx/schemas"
if [[ -f "${BMS_SCHEMA_DIR}/gschemas.compiled" ]]; then
  SCHEMA_ERR=0
  for p in "${REPO_ROOT}/v2/profiles/"*.conf; do
    while IFS= read -r line || [[ -n "${line}" ]]; do
      [[ -z "${line}" || "${line}" == \#* || "${line}" == *=* ]] && continue
      IFS=$'\t' read -r schema key val <<< "${line}"
      case "${schema}" in
        org.gnome.shell.extensions.blur-my-shell*)
          if ! gsettings --schemadir "${BMS_SCHEMA_DIR}" list-keys "${schema}" 2>/dev/null | grep -qx "${key}"; then
            bad "Invalid BMS key in $(basename "${p}"): ${schema}.${key}"
            SCHEMA_ERR=1
          fi
          ;;
      esac
    done < "${p}"
  done
  [[ "${SCHEMA_ERR}" -eq 0 ]] && ok "All v2 profile keys validated against live Blur My Shell v81 schema"
fi

# 8. Failed units & journal error count
F_SYS="$(systemctl --failed --no-legend 2>/dev/null | wc -l || echo 0)"
F_USR="$(systemctl --user --failed --no-legend 2>/dev/null | wc -l || echo 0)"
[[ "${F_SYS}" -eq 0 && "${F_USR}" -eq 0 ]] && ok "0 failed systemd/user units" || warn "Failed units: system=${F_SYS} user=${F_USR}"

if command -v journalctl >/dev/null 2>&1; then
  JS_ERRS="$(journalctl --user -b /usr/bin/gnome-shell --no-pager 2>/dev/null | grep -c 'JS ERROR' || true)"
  echo "INFO: Current boot gnome-shell JS ERROR entries: ${JS_ERRS} (compare vs pre-migration baseline)"
fi

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
