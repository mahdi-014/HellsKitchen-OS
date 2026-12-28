#!/usr/bin/env bash
# HellsKitchen OS — Phase 14 Read-Only Verification
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Existing Applications Preserved ==="
dpkg-query -W -f='${Status}\n' antigravity-app 2>/dev/null | grep -q 'install ok installed' \
  && ok "antigravity-app package preserved ($(dpkg-query -W -f='${Version}\n' antigravity-app))" \
  || bad "antigravity-app missing!"
[[ -f /usr/share/applications/antigravity-app.desktop && -x /opt/Antigravity/antigravity-app ]] \
  && ok "antigravity-app launcher & binary preserved" \
  || warn "antigravity-app launcher/binary not visible in this environment"
dpkg-query -W -f='${Status}\n' firefox 2>/dev/null | grep -q 'install ok installed' \
  && ok "Firefox preserved" || warn "Firefox not detected"

echo ""
echo "=== 2. Phase 14 Applications ==="
command -v brave-browser >/dev/null 2>&1 && ok "Brave Stable installed ($(brave-browser --version 2>/dev/null | head -n1))" || warn "Brave not installed yet"
dpkg-query -W -f='${Status}\n' chatgpt 2>/dev/null | grep -q 'install ok installed' \
  && ok "ChatGPT Desktop installed ($(dpkg-query -W -f='${Version}\n' chatgpt))" || warn "ChatGPT Desktop not installed yet"
[[ -f "${HOME}/.local/share/applications/hellskitchen-gemini.desktop" ]] \
  && ok "Gemini Brave web-app launcher present" || warn "Gemini launcher not created yet"
[[ -x "${HOME}/.local/bin/obscura" ]] \
  && ok "Obscura binary present (~/.local/bin/obscura)" || warn "Obscura not installed yet"

echo ""
echo "=== 2B. Antigravity Standalone IDE Full Integration ==="
IDE_DESKTOP="${HOME}/.local/share/applications/antigravity-ide.desktop"
IDE_EXEC=""
if [[ -f "${IDE_DESKTOP}" ]]; then
  ok "IDE desktop launcher exists: ${IDE_DESKTOP}"
  if command -v desktop-file-validate >/dev/null 2>&1; then
    desktop-file-validate "${IDE_DESKTOP}" >/dev/null 2>&1 \
      && ok "IDE desktop launcher passes desktop-file-validate" \
      || bad "IDE desktop launcher FAILED desktop-file-validate"
  fi
  RAW_EXEC="$(grep -m1 '^Exec=' "${IDE_DESKTOP}" | sed 's/^Exec=//')"
  IDE_EXEC="$(python3 - "${RAW_EXEC}" <<'PY'
import shlex, sys
parts = shlex.split(sys.argv[1])
print(parts[0] if parts else "")
PY
)"
  if [[ -n "${IDE_EXEC}" && -f "${IDE_EXEC}" ]]; then
    ok "IDE executable exists: ${IDE_EXEC}"
    [[ -x "${IDE_EXEC}" ]] && ok "IDE executable is runnable (+x)" || bad "IDE executable lacks +x permission: ${IDE_EXEC}"
    [[ "${IDE_EXEC}" != /opt/Antigravity* ]] && ok "IDE executable is separate from Antigravity App" || bad "IDE launcher wrongly points to /opt/Antigravity!"
  else
    bad "IDE launcher Exec= path is invalid or missing: '${IDE_EXEC}'"
  fi
  # Check GNOME desktop database discoverability (no GUI launch).
  if [[ -f "${HOME}/.local/share/applications/mimeinfo.cache" ]] || command -v gio >/dev/null 2>&1; then
    if python3 - <<'PY'
import os, subprocess, sys
desktop_id = "antigravity-ide.desktop"
path = os.path.expanduser(f"~/.local/share/applications/{desktop_id}")
if not os.path.isfile(path):
    sys.exit(1)
# Check not Hidden=true or NoDisplay=true
txt = open(path, encoding="utf-8", errors="ignore").read()
for line in txt.splitlines():
    if line.strip().lower() in ("hidden=true", "nodisplay=true"):
        sys.exit(2)
sys.exit(0)
PY
    then
      ok "IDE launcher is visible and discoverable by GNOME"
    else
      bad "IDE launcher is hidden or marked NoDisplay=true"
    fi
  fi
else
  bad "IDE desktop launcher missing: ${IDE_DESKTOP} (run scripts/14-antigravity-ide-fix.sh)"
fi

echo ""
echo "=== 2C. Shortcuts & Dock Integration ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "D-Bus unavailable — shortcut & dock checks skipped inside sandbox"
else
  # Verify Super+Shift+A (Antigravity App) and Super+Shift+I (Antigravity IDE)
  CUSTOM_LIST="$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)"
  APP_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-antigravity/"
  IDE_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-antigravity-ide/"

  if echo "${CUSTOM_LIST}" | grep -q "${APP_PATH}" \
     && [[ "$(gsettings get "org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${APP_PATH}" binding)" == "'<Super><Shift>a'" ]]; then
    ok "Shortcut Super+Shift+A preserved for Antigravity App"
  else
    bad "Shortcut Super+Shift+A for Antigravity App missing or altered"
  fi

  if echo "${CUSTOM_LIST}" | grep -q "${IDE_PATH}" \
     && [[ "$(gsettings get "org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${IDE_PATH}" binding)" == "'<Super><Shift>i'" ]]; then
    IDE_SC_CMD="$(gsettings get "org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${IDE_PATH}" command)"
    ok "Shortcut Super+Shift+I configured for Antigravity IDE (${IDE_SC_CMD})"
  else
    bad "Shortcut Super+Shift+I for Antigravity IDE is NOT configured"
  fi

  FAVS="$(gsettings get org.gnome.shell favorite-apps)"
  echo "[INFO] Dock favorites: ${FAVS}"
  echo "${FAVS}" | grep -q "'antigravity-ide.desktop'" \
    && ok "Dock contains 'antigravity-ide.desktop'" \
    || bad "Dock is missing 'antigravity-ide.desktop'"
  echo "${FAVS}" | grep -q "'antigravity-app.desktop'" \
    && ok "Dock preserves 'antigravity-app.desktop'" \
    || bad "Dock is missing 'antigravity-app.desktop'"
fi

echo ""
echo "=== 3. AI Workspace & Prompt Library ==="
for d in Programming Debugging Research Academic Software-Engineering UI-UX Automation; do
  [[ -d "${HOME}/AI-Workspace/Prompts/${d}" ]] && ok "~/AI-Workspace/Prompts/${d}" || warn "Missing ~/AI-Workspace/Prompts/${d}"
done
if [[ -d "${HOME}/AI-Workspace/Prompts" ]]; then
  CNT="$(find "${HOME}/AI-Workspace/Prompts" -type f -name '*.md' | wc -l)"
  [[ "${CNT}" -ge 15 ]] && ok "Reusable prompts count: ${CNT}" || warn "Prompts count: ${CNT} (expected >= 15)"
fi

echo ""
echo "=== 4. Resource Hygiene ==="
echo "[INFO] Autostart dir entries: $(ls -1 "${HOME}/.config/autostart" 2>/dev/null | wc -l || echo 0)"
echo "[INFO] Default browser      : $(xdg-settings get default-web-browser 2>/dev/null || echo 'unverified')"
[[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && echo "[INFO] Dock favorites       : $(gsettings get org.gnome.shell favorite-apps)" || warn "D-Bus unavailable — live dock/shortcuts unverified"

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
