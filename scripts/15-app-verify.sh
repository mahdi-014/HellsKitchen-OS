#!/usr/bin/env bash
# HellsKitchen OS — Phase 15 Read-Only Verification
set -uo pipefail

PASS=0
FAIL=0
WARN=0
ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Authorized Phase 15 Applications ==="
dpkg-query -W -f='${Status}\n' onlyoffice-desktopeditors 2>/dev/null | grep -q 'install ok installed' \
  && ok "ONLYOFFICE Desktop Editors installed" || warn "ONLYOFFICE not installed yet"
dpkg-query -W -f='${Status}\n' obsidian 2>/dev/null | grep -q 'install ok installed' \
  && ok "Obsidian installed" || warn "Obsidian not installed yet"
dpkg-query -W -f='${Status}\n' vlc 2>/dev/null | grep -q 'install ok installed' \
  && ok "VLC installed" || warn "VLC not installed yet"
dpkg-query -W -f='${Status}\n' localsend 2>/dev/null | grep -q 'install ok installed' \
  && ok "LocalSend installed" || warn "LocalSend not installed yet"
[[ -f "${HOME}/.local/share/applications/hellskitchen-whatsapp.desktop" ]] \
  && ok "WhatsApp Brave launcher present" || warn "WhatsApp launcher not created yet"
[[ -x "${HOME}/.local/opt/telegram/Telegram" && -f "${HOME}/.local/share/applications/telegram-desktop.desktop" ]] \
  && ok "Telegram Desktop & launcher present" || warn "Telegram Desktop not installed yet"
dpkg-query -W -f='${Status}\n' gnome-sushi 2>/dev/null | grep -q 'install ok installed' \
  && ok "GNOME Sushi installed" || warn "GNOME Sushi not installed yet"

echo ""
echo "=== 2. Obsidian Knowledge Vault ==="
VAULT="${HOME}/Documents/Mahdi-Knowledge-Base"
if [[ -f "${VAULT}/Home.md" ]]; then
  ok "Vault Home.md exists"
  CNT="$(find "${VAULT}/11-Templates" -type f -name '*.md' 2>/dev/null | wc -l)"
  [[ "${CNT}" -ge 10 ]] && ok "Vault templates count: ${CNT}" || warn "Vault templates count: ${CNT} (expected >= 10)"
else
  warn "Obsidian vault not created yet (run 15-obsidian-vault.sh)"
fi

echo ""
echo "=== 3. Clipboard Indicator ==="
if [[ -d "${HOME}/.local/share/gnome-shell/extensions/clipboard-indicator@tudmotu.com" ]]; then
  ok "Clipboard Indicator extension directory present"
else
  warn "Clipboard Indicator not installed yet (install via Extension Manager)"
fi

echo ""
echo "=== 4. Preserved Invariants ==="
echo "[INFO] Bengali font: $(fc-match 'Noto Sans Bengali' 2>/dev/null || echo 'missing')"
[[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] \
  && echo "[INFO] Dock favorites (should remain 8 items): $(gsettings get org.gnome.shell favorite-apps)" \
  || warn "D-Bus unavailable — live dock/shortcuts skipped inside sandbox"
echo "[INFO] Autostart entries: $(ls -1 "${HOME}/.config/autostart" 2>/dev/null | wc -l || echo 0)"

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
