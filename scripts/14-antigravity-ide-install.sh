#!/usr/bin/env bash
# HellsKitchen OS — Phase 14: Google Antigravity Standalone IDE Installer
# Source: https://antigravity.google/download/
# STRICTLY preserves existing 'antigravity-app' (2.43.1), its conversations, config & auth.
# Supports official downloaded .deb OR .tar.gz with conflict checking against antigravity-app.
set -euo pipefail

DRY_RUN=0
PKG_PATH=""
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    *)         PKG_PATH="$1"; shift ;;
  esac
done

echo "=== Existing Antigravity App Check (MUST be preserved) ==="
if dpkg-query -W -f='${Status}\n' antigravity-app 2>/dev/null | grep -q 'install ok installed'; then
  echo "[OK] Preserving antigravity-app: $(dpkg-query -W -f='${Version}\n' antigravity-app)"
else
  echo "[WARN] antigravity-app not detected."
fi

if dpkg-query -W -f='${Status}\n' antigravity 2>/dev/null | grep -q 'install ok installed'; then
  echo "[SKIP] Antigravity Standalone IDE ('antigravity') already installed: $(dpkg-query -W -f='${Version}\n' antigravity)"
  exit 0
fi

if [[ -z "${PKG_PATH}" ]]; then
  shopt -s nullglob
  CANDIDATES=("${HOME}/Downloads"/antigravity-ide*.deb "${HOME}/Downloads"/Antigravity-IDE*.tar.gz "${HOME}/Downloads"/antigravity_*.deb "${HOME}/Downloads"/Antigravity*.tar.gz)
  shopt -u nullglob
  if [[ "${#CANDIDATES[@]}" -eq 1 ]]; then
    PKG_PATH="${CANDIDATES[0]}"
  elif [[ "${#CANDIDATES[@]}" -gt 1 ]]; then
    echo "Multiple candidate archives found; pass the exact path explicitly:" >&2
    printf '  %s\n' "${CANDIDATES[@]}" >&2
    exit 1
  fi
fi

if [[ -z "${PKG_PATH}" || ! -f "${PKG_PATH}" ]]; then
  echo "INFO: No local Antigravity Standalone IDE package found."
  echo "Download the official Linux x64 Standalone IDE (.deb or .tar.gz) from:"
  echo "  https://antigravity.google/download/"
  echo "  (Confirm it is 'Antigravity IDE' — NOT 'Antigravity App' which is already installed!)"
  echo "Then run:"
  echo "  $0 ~/Downloads/<antigravity-ide-file>"
  [[ "${DRY_RUN}" -eq 1 ]] && exit 0 || exit 1
fi

PKG_PATH="$(realpath "${PKG_PATH}")"
echo "Local package : ${PKG_PATH}"
echo "SHA-256       : $(sha256sum "${PKG_PATH}")"

if [[ "${PKG_PATH}" == *.deb ]]; then
  DEB_NAME="$(dpkg-deb -f "${PKG_PATH}" Package)"
  DEB_ARCH="$(dpkg-deb -f "${PKG_PATH}" Architecture)"
  echo "Package name  : ${DEB_NAME} (${DEB_ARCH})"
  if [[ "${DEB_NAME}" == "antigravity-app" ]]; then
    echo "ERROR: This is 'antigravity-app' (already installed!), NOT the Standalone IDE. Aborting." >&2
    exit 1
  fi
  if [[ "${DEB_ARCH}" != "amd64" ]]; then
    echo "ERROR: Expected amd64 package, got '${DEB_ARCH}'." >&2
    exit 1
  fi
  echo "=== Checking File Conflicts Against antigravity-app ==="
  CONFLICTS="$(comm -12 <(dpkg -L antigravity-app 2>/dev/null | grep -E '^/opt/|^/usr/bin/|^/usr/share/applications/' | sort -u) <(dpkg-deb -c "${PKG_PATH}" | awk '{print $6}' | sed 's|^\.||' | grep -E '^/opt/|^/usr/bin/|^/usr/share/applications/' | sort -u) || true)"
  if [[ -n "${CONFLICTS}" ]]; then
    echo "ERROR: File conflicts detected with existing antigravity-app:" >&2
    echo "${CONFLICTS}" >&2
    exit 1
  fi
  echo "[OK] Zero /opt, /usr/bin, or .desktop path conflicts with antigravity-app."

  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] Would run: sudo apt install '${PKG_PATH}' (interactive, no -y)"
    exit 0
  fi
  read -r -p "Install Antigravity Standalone IDE '${DEB_NAME}' via APT? [y/N]: " ans
  [[ "${ans}" == "y" || "${ans}" == "Y" ]] || { echo "Cancelled."; exit 0; }
  sudo apt install "${PKG_PATH}"
elif [[ "${PKG_PATH}" == *.tar.gz ]]; then
  INSTALL_DIR="${HOME}/.local/opt/antigravity-ide"
  echo "Will extract into user-level directory: ${INSTALL_DIR} (keeps /opt/Antigravity untouched!)"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] Would extract '${PKG_PATH}' -> '${INSTALL_DIR}' and create user .desktop launcher."
    exit 0
  fi
  read -r -p "Extract official Antigravity IDE tarball to '${INSTALL_DIR}'? [y/N]: " ans
  [[ "${ans}" == "y" || "${ans}" == "Y" ]] || { echo "Cancelled."; exit 0; }
  mkdir -p "${INSTALL_DIR}"
  tar -xzf "${PKG_PATH}" -C "${INSTALL_DIR}" --strip-components=1
  echo "Extracted cleanly to ${INSTALL_DIR}."
  echo "Create launcher manually after confirming main binary path inside ${INSTALL_DIR}."
else
  echo "ERROR: Unsupported format (expected .deb or .tar.gz)." >&2
  exit 1
fi
