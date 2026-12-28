#!/usr/bin/env bash
# HellsKitchen OS — Phase 19H Read-Only Screenshot & Clipboard History Audit
# Zero sudo. Zero installs. Zero modifications. Zero clipboard contents read or printed.
set -uo pipefail

EXT_UUID="clipboard-history@manouchehr"
EXT_DIR=""
for c in "${HOME}/.local/share/gnome-shell/extensions/${EXT_UUID}" "/usr/share/gnome-shell/extensions/${EXT_UUID}"; do
  [[ -d "${c}" ]] && EXT_DIR="${c}" && break
done

echo "============================================================"
echo "HellsKitchen OS — Phase 19H Read-Only Audit"
echo "============================================================"
echo "SESSION_TYPE : ${XDG_SESSION_TYPE:-unset}"
echo "DBUS_SESSION : $([[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && echo 'present' || echo 'UNSET (live session checks show defaults)')"

echo ""
echo "=== 1. Screenshot Shortcuts & Wine / Lightshot Assessment ==="
echo "  show-screenshot-ui : $(gsettings get org.gnome.shell.keybindings show-screenshot-ui 2>/dev/null || echo 'N/A')"
echo "  screenshot         : $(gsettings get org.gnome.shell.keybindings screenshot 2>/dev/null || echo 'N/A')"
echo "  screenshot-window  : $(gsettings get org.gnome.shell.keybindings screenshot-window 2>/dev/null || echo 'N/A')"
echo "  wine installed?    : $(command -v wine >/dev/null 2>&1 && wine --version || echo 'no (NOT installed)')"
if ! command -v wine >/dev/null 2>&1; then
  WINE_EST="$(apt-get --print-uris -qq install wine 2>/dev/null | awk '{s+=$3; n++} END {printf "%.1f MiB (%d packages)", s/1048576, n}' || echo 'unavailable')"
  echo "  APT sim 'wine'     : ${WINE_EST} (amd64; 32-bit multiarch wine32 would be larger)"
fi
echo "  Wayland verdict    : Lightshot via Wine CANNOT reliably capture native Wayland windows or"
echo "                       dual-monitor Wayland desktops (black screen / global PrintScreen blocked)."
echo "  Native alternatives: flameshot ($(apt-cache policy flameshot 2>/dev/null | awk '/Candidate:/{print $2}')), ksnip ($(apt-cache policy ksnip 2>/dev/null | awk '/Candidate:/{print $2}')) — NOT installed."

echo ""
echo "=== 2. Duplicate Clipboard Manager Check ==="
for tool in gpaste-client copyq clipman wl-paste xclip; do
  printf "  CLI %-16s : %s\n" "${tool}" "$(command -v "${tool}" >/dev/null 2>&1 && echo 'INSTALLED' || echo 'absent')"
done
if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && command -v gnome-extensions >/dev/null 2>&1; then
  DUP_EXTS="$(gnome-extensions list --enabled 2>/dev/null | grep -iE "clip|gpaste|pano" | grep -vx "${EXT_UUID}" || true)"
  echo "  Other enabled clipboard extensions: ${DUP_EXTS:-none}"
fi

echo ""
echo "=== 3. Super+V & Super+M Binding Check ==="
echo "  toggle-message-tray : $(gsettings get org.gnome.shell.keybindings toggle-message-tray 2>/dev/null || echo 'N/A')"
if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "  (Check custom shortcuts for Super+V)"
  python3 - <<'PY' 2>/dev/null || true
import ast, subprocess
raw = subprocess.check_output(["gsettings", "get", "org.gnome.settings-daemon.plugins.media-keys", "custom-keybindings"], text=True).strip()
hits = []
if not raw.startswith("@as"):
    for p in ast.literal_eval(raw):
        sc = f"org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:{p}"
        b = subprocess.check_output(["gsettings", "get", sc, "binding"], text=True).strip()
        if "super" in b.lower() and b.lower().endswith("v'"):
            hits.append((p, b))
print("  Custom Super+V conflicts:", hits if hits else "none")
PY
fi

echo ""
echo "=== 4. Target Extension: ${EXT_UUID} (ID 10613) ==="
if [[ -z "${EXT_DIR}" ]]; then
  echo "  Status: NOT installed yet."
  echo "  Install via Extension Manager (or https://extensions.gnome.org/extension/10613/clipboard-history/)."
else
  echo "  Path  : ${EXT_DIR}"
  if [[ -f "${EXT_DIR}/metadata.json" ]]; then
    python3 - "${EXT_DIR}/metadata.json" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
print(f"  Name  : {m.get('name')} | Version: {m.get('version')} | Shell: {m.get('shell-version')}")
PY
  fi
  if [[ -d "${EXT_DIR}/schemas" && -f "${EXT_DIR}/schemas/gschemas.compiled" ]]; then
    echo "  Discovered schema keys:"
    SCHEMA_ID="$(grep -hoE 'schema id="[^"]+"' "${EXT_DIR}/schemas"/*.xml 2>/dev/null | head -n1 | cut -d'"' -f2 || true)"
    echo "  Schema ID: ${SCHEMA_ID:-unknown}"
    if [[ -n "${SCHEMA_ID}" ]]; then
      gsettings --schemadir "${EXT_DIR}/schemas" list-recursively "${SCHEMA_ID}" 2>/dev/null | sed 's/^/    /' || true
    fi
  else
    echo "  [WARN] schemas/gschemas.compiled missing in ${EXT_DIR}"
  fi
fi

echo ""
echo "Zero settings modified. Zero clipboard contents inspected."
