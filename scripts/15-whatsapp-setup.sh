#!/usr/bin/env bash
# HellsKitchen OS — Phase 15: WhatsApp Brave Web-App Launcher
# Reuses existing Brave Browser (NO Electron wrapper, NO extension, NO autostart, NO cookie access).
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BRAVE_BIN="$(command -v brave-browser || command -v brave || true)"
if [[ -z "${BRAVE_BIN}" ]]; then
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    BRAVE_BIN="/usr/bin/brave-browser"
    echo "[DRY-RUN] INFO: brave-browser not visible in this environment."
  else
    echo "ERROR: Brave Browser not installed. Install Brave first." >&2
    exit 1
  fi
fi

ICON_NAME="web-browser"
[[ -f "${HOME}/.local/share/icons/hellskitchen-whatsapp.png" ]] && ICON_NAME="${HOME}/.local/share/icons/hellskitchen-whatsapp.png"

APP_DIR="${HOME}/.local/share/applications"
DESKTOP_FILE="${APP_DIR}/hellskitchen-whatsapp.desktop"

# Skip recreating obsolete --app= launcher if native Brave PWA (--app-id=) already exists
if grep -rliE -- "--app-id=" "${APP_DIR}"/brave-*.desktop 2>/dev/null | xargs -r grep -li "^Name=.*WhatsApp" >/dev/null 2>&1; then
  echo "[SKIP] Native Brave PWA for WhatsApp already exists in ${APP_DIR} (avoiding duplicate launcher)."
  exit 0
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would create: ${DESKTOP_FILE}"
  echo "[DRY-RUN] Exec=${BRAVE_BIN} --app=https://web.whatsapp.com/ --class=WhatsAppWebApp"
  exit 0
fi

mkdir -p "${APP_DIR}"
cat > "${DESKTOP_FILE}" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=WhatsApp
Comment=WhatsApp Web App (via Brave Browser)
Exec=${BRAVE_BIN} --app=https://web.whatsapp.com/ --class=WhatsAppWebApp
Icon=${ICON_NAME}
Terminal=false
Categories=Network;InstantMessaging;Chat;
StartupWMClass=WhatsAppWebApp
StartupNotify=true
EOF
chmod 644 "${DESKTOP_FILE}"
command -v desktop-file-validate >/dev/null 2>&1 && desktop-file-validate "${DESKTOP_FILE}"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${APP_DIR}" 2>/dev/null || true

echo "APPLIED: ${DESKTOP_FILE}"
echo "Open WhatsApp from Applications and scan the QR code manually with your phone."
