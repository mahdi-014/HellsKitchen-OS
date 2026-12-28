#!/usr/bin/env bash
# HellsKitchen OS — Phase 15: Official Telegram Desktop Installer (User-Level)
# NOTE: 'telegram-desktop' is NOT packaged in Ubuntu 26.04 (resolute) APT.
# Official source: https://desktop.telegram.org/ (Linux x64 tarball -> ~/.local/opt/telegram).
# Zero unofficial clients, zero autostart, zero credential/session access.
set -euo pipefail

DRY_RUN=0
TAR_PATH=""
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    *)         TAR_PATH="$1"; shift ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Install Telegram Desktop user-level only (do NOT run as root/sudo)." >&2
  exit 1
fi

INSTALL_DIR="${HOME}/.local/opt/telegram"
DESKTOP_FILE="${HOME}/.local/share/applications/telegram-desktop.desktop"

if [[ -x "${INSTALL_DIR}/Telegram" ]]; then
  echo "[SKIP] Official Telegram Desktop already present at ${INSTALL_DIR}/Telegram"
  exit 0
fi

[[ "$(uname -m)" == "x86_64" ]] || { echo "ERROR: Expected x86_64 Linux." >&2; exit 1; }

if [[ -z "${TAR_PATH}" ]]; then
  shopt -s nullglob
  CANDS=("${HOME}/Downloads"/tsetup*.tar.xz "${HOME}/Downloads"/telegram*.tar.xz)
  shopt -u nullglob
  [[ "${#CANDS[@]}" -eq 1 ]] && TAR_PATH="${CANDS[0]}"
fi

if [[ -z "${TAR_PATH}" || ! -f "${TAR_PATH}" ]]; then
  echo "INFO: No local official Telegram tarball found."
  echo "Download the official Linux 64-bit archive from:"
  echo "  https://desktop.telegram.org/"
  echo "Then run: $0 ~/Downloads/tsetup.*.tar.xz"
  [[ "${DRY_RUN}" -eq 1 ]] && exit 0 || exit 1
fi

TAR_PATH="$(realpath "${TAR_PATH}")"
echo "Archive : ${TAR_PATH}"
echo "Size    : $(du -h "${TAR_PATH}" | awk '{print $1}')"
echo "SHA-256 : $(sha256sum "${TAR_PATH}")"

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would extract official Telegram binary to ${INSTALL_DIR} and create ${DESKTOP_FILE}"
  exit 0
fi

read -r -p "Extract official Telegram Desktop to '${INSTALL_DIR}' (no autostart)? [y/N]: " ans
[[ "${ans}" == "y" || "${ans}" == "Y" ]] || { echo "Cancelled."; exit 0; }

mkdir -p "${INSTALL_DIR}"
tar -xJf "${TAR_PATH}" -C "${INSTALL_DIR}" --strip-components=1
chmod +x "${INSTALL_DIR}/Telegram"

mkdir -p "${HOME}/.local/share/applications"
cat > "${DESKTOP_FILE}" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Telegram Desktop
Comment=Official Telegram Desktop messaging app
Exec=${INSTALL_DIR}/Telegram -- %u
Icon=telegram
Terminal=false
Categories=Chat;Network;InstantMessaging;
MimeType=x-scheme-handler/tg;
StartupNotify=true
StartupWMClass=TelegramDesktop
EOF
chmod 644 "${DESKTOP_FILE}"
command -v desktop-file-validate >/dev/null 2>&1 && desktop-file-validate "${DESKTOP_FILE}"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${HOME}/.local/share/applications" 2>/dev/null || true

echo "Installed: ${INSTALL_DIR}/Telegram"
echo "Sign in manually via QR code or phone number. Disable 'Launch Telegram when system starts' if prompted."
