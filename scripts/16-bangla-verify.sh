#!/usr/bin/env bash
# HellsKitchen OS — Phase 16 Read-Only Verification
# Note: Never claims GUI typing tests passed — prints manual checklist clearly!
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Packages & Framework Cleanliness ==="
dpkg-query -W -f='${Status}\n' ibus 2>/dev/null | grep -q 'install ok installed' && ok "ibus installed" || bad "ibus missing"
dpkg-query -W -f='${Status}\n' ibus-avro 2>/dev/null | grep -q 'install ok installed' && ok "ibus-avro installed" || warn "ibus-avro not installed yet"
! dpkg-query -W -f='${Status}\n' fcitx5 2>/dev/null | grep -q 'install ok installed' && ok "No conflicting fcitx5 installed" || bad "fcitx5 installed alongside IBus!"

echo ""
echo "=== 2. Bengali Academic Fonts ==="
[[ -f /usr/share/fonts/truetype/noto/NotoSansBengali-Regular.ttf ]] && ok "Noto Sans Bengali Regular" || bad "Noto Sans Bengali Regular missing"
[[ -f /usr/share/fonts/truetype/noto/NotoSansBengali-Bold.ttf ]] && ok "Noto Sans Bengali Bold" || bad "Noto Sans Bengali Bold missing"
[[ -f /usr/share/fonts/truetype/noto/NotoSerifBengali-Regular.ttf ]] && ok "Noto Serif Bengali Regular" || bad "Noto Serif Bengali Regular missing"
[[ -f /usr/share/fonts/truetype/noto/NotoSerifBengali-Bold.ttf ]] && ok "Noto Serif Bengali Bold" || bad "Noto Serif Bengali Bold missing"
fc-match 'sans-serif:lang=bn' | grep -qi 'NotoSansBengali' && ok "sans-serif:lang=bn -> Noto Sans Bengali" || warn "Unexpected sans-serif:lang=bn fallback"
fc-match 'serif:lang=bn' | grep -qi 'NotoSerifBengali' && ok "serif:lang=bn -> Noto Serif Bengali" || warn "Unexpected serif:lang=bn fallback"

echo ""
echo "=== 3. Desktop Font & Input Source Preservation ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "D-Bus unavailable — live input-sources & font checks skipped inside sandbox."
else
  SRC="$(gsettings get org.gnome.desktop.input-sources sources)"
  echo "[INFO] input-sources = ${SRC}"
  echo "${SRC}" | grep -q "('xkb', 'us')" && ok "English ('xkb', 'us') preserved" || bad "English layout missing!"
  echo "${SRC}" | grep -qi "avro" && ok "Avro input source present" || warn "Avro input source not configured yet"
  echo "[INFO] switch-input-source = $(gsettings get org.gnome.desktop.wm.keybindings switch-input-source)"
  [[ "$(gsettings get org.gnome.desktop.interface font-name)" == "'Inter 11'" ]] && ok "Inter 11 preserved" || warn "Interface font changed"
  [[ "$(gsettings get org.gnome.desktop.interface monospace-font-name)" == "'JetBrains Mono 11'" ]] && ok "JetBrains Mono 11 preserved" || warn "Monospace font changed"
fi

echo ""
echo "=== 4. Manual GUI Typing Verification (NOT auto-tested!) ==="
echo "Switch with Super+Space and test rendering, typing, conjuncts & copy/paste in:"
echo "  ChatGPT, Antigravity App, Antigravity IDE, Brave, Gemini, WhatsApp, Telegram, ONLYOFFICE, Obsidian, Files, Ptyxis"
echo "Sample strings: see docs/BANGLA_TYPING_GUIDE.md"

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
