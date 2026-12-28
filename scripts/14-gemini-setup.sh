#!/usr/bin/env bash
# HellsKitchen OS — Phase 14: Google Gemini Brave Web-App Launcher
# NOTE: Google does NOT provide an official native Linux Gemini desktop app.
# Creates a lightweight Brave '--app=' launcher (NOT a native app, zero Electron wrapper,
# zero sandbox disabling, zero cookie/token access, zero background services).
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
    echo "[DRY-RUN] INFO: brave-browser not installed yet (run 14-brave-install.sh first)."
  else
    echo "ERROR: Brave Browser is not installed yet. Run scripts/14-brave-install.sh first." >&2
    exit 1
  fi
fi

ICON_DIR="${HOME}/.local/share/icons/hicolor/256x256/apps"
ICON_NAME="web-browser"
# Reuse local official icon if user placed one at ~/.local/share/icons/hellskitchen-gemini.png
if [[ -f "${HOME}/.local/share/icons/hellskitchen-gemini.png" ]]; then
  ICON_NAME="${HOME}/.local/share/icons/hellskitchen-gemini.png"
elif [[ -f "${ICON_DIR}/hellskitchen-gemini.png" ]]; then
  ICON_NAME="hellskitchen-gemini"
fi

APP_DIR="${HOME}/.local/share/applications"
DESKTOP_FILE="${APP_DIR}/hellskitchen-gemini.desktop"

# Skip recreating obsolete --app= launcher if native Brave PWA (--app-id=) already exists
if grep -rliE -- "--app-id=" "${APP_DIR}"/brave-*.desktop 2>/dev/null | xargs -r grep -li "^Name=.*Gemini" >/dev/null 2>&1; then
  echo "[SKIP] Native Brave PWA for Gemini already exists in ${APP_DIR} (avoiding duplicate launcher)."
  exit 0
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would create Brave web-app launcher: ${DESKTOP_FILE}"
  echo "[DRY-RUN] Exec=${BRAVE_BIN} --app=https://gemini.google.com/ --class=GeminiWebApp"
  echo "[DRY-RUN] Icon=${ICON_NAME}"
  echo "[DRY-RUN] Clearly labelled as Brave Web App (no native Linux app exists from Google)."
  exit 0
fi

mkdir -p "${APP_DIR}"
cat > "${DESKTOP_FILE}" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Gemini
Comment=Google Gemini Web App (via Brave Browser)
Exec=${BRAVE_BIN} --app=https://gemini.google.com/ --class=GeminiWebApp
Icon=${ICON_NAME}
Terminal=false
Categories=Network;Utility;
StartupWMClass=GeminiWebApp
StartupNotify=true
EOF

chmod 644 "${DESKTOP_FILE}"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${APP_DIR}" 2>/dev/null || true

echo "APPLIED: Created ${DESKTOP_FILE}"
echo "Launcher uses Brave app mode (sandbox intact, no cookies/tokens touched, no autostart)."
echo "Alternative: Open https://gemini.google.com/ in Brave -> Menu -> Save and share -> Install page as app."
