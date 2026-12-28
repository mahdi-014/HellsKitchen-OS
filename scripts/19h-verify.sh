#!/usr/bin/env bash
# HellsKitchen OS — Phase 19H Read-Only Verification (Non-Root)
set -uo pipefail

PASS=0; FAIL=0; WARN=0
ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Screenshot Shortcuts & Lightshot/Wine Policy ==="
if command -v wine >/dev/null 2>&1; then
  warn "Wine is installed (verify Lightshot live dual-monitor Wayland capture before replacing Print!)"
else
  ok "Wine not installed (Wayland security & lean footprint preserved)"
fi
SS_UI="$(gsettings get org.gnome.shell.keybindings show-screenshot-ui 2>/dev/null || echo '')"
echo "${SS_UI}" | grep -qi "Print" && ok "Native Print Screen preserved (${SS_UI})" || warn "show-screenshot-ui = ${SS_UI}"
echo "${SS_UI}" | grep -qi "<Super><Shift>s" && ok "Super+Shift+S native fallback preserved" || warn "Super+Shift+S not present in show-screenshot-ui (${SS_UI})"

echo ""
echo "=== 2. Clipboard History Extension (clipboard-history@manouchehr) ==="
EXT_UUID="clipboard-history@manouchehr"
EXT_DIR=""
for c in "${HOME}/.local/share/gnome-shell/extensions/${EXT_UUID}" "/usr/share/gnome-shell/extensions/${EXT_UUID}"; do
  [[ -d "${c}" ]] && EXT_DIR="${c}" && break
done
if [[ -z "${EXT_DIR}" ]]; then
  warn "${EXT_UUID} not installed yet (install via Extension Manager / EGO 10613)"
else
  ok "${EXT_UUID} installed at ${EXT_DIR}"
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && command -v gnome-extensions >/dev/null 2>&1; then
    gnome-extensions list --enabled 2>/dev/null | grep -qx "${EXT_UUID}" && ok "${EXT_UUID} enabled" || warn "${EXT_UUID} installed but disabled"
    DUP="$(gnome-extensions list --enabled 2>/dev/null | grep -iE "clip|gpaste|pano" | grep -vx "${EXT_UUID}" || true)"
    [[ -z "${DUP}" ]] && ok "Zero duplicate clipboard extensions enabled" || bad "Duplicate clipboard extension enabled: ${DUP}"
  fi
fi

echo ""
echo "=== 3. Super+M Notifications Preserved & Privacy Exclusion ==="
MT="$(gsettings get org.gnome.shell.keybindings toggle-message-tray 2>/dev/null || echo '')"
echo "${MT}" | grep -qi "<Super>m" && ok "Notifications preserved on Super+M (${MT})" || bad "Super+M missing from toggle-message-tray (${MT})"
if grep -q "clipboard-history" /home/mahdi/Ubuntu-Setup/recovery/manifests/exclusions.txt 2>/dev/null; then
  ok "Clipboard cache explicitly listed in recovery/manifests/exclusions.txt"
else
  warn "Add clipboard-history@manouchehr to recovery/manifests/exclusions.txt"
fi
if find /home/mahdi/Ubuntu-Setup/backups -iname "*clipboard-history*" 2>/dev/null | grep -q .; then
  bad "Clipboard runtime cache found inside backups/!"
else
  ok "Zero clipboard runtime data inside backups/"
fi

echo ""
echo "=== 4. Physical GUI Verification Reminder ==="
echo "Automated checks do NOT confirm GUI behavior — test physically:"
echo "  - Super+V opens clipboard history (text + image copy, search, pin, auto-paste)"
echo "  - Super+M still opens notification tray"
echo "  - Print / Super+Shift+S capture both monitors cleanly"
echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
