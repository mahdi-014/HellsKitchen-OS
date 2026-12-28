#!/usr/bin/env bash
# HellsKitchen OS — Phase 14: Official OpenAI ChatGPT Desktop Installer (.deb x64)
# Source: https://learn.chatgpt.com/docs/linux/linux-app
# Verifies architecture, dpkg metadata, optional SHA-256 checksum, and installs via APT.
# NEVER installs unofficial wrappers or third-party snaps.
set -euo pipefail

DRY_RUN=0
DEB_PATH=""
SHA_FILE=""

while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --sha256)  SHA_FILE="${2:-}"; shift 2 ;;
    *)         DEB_PATH="$1"; shift ;;
  esac
done

if dpkg-query -W -f='${Status}\n' chatgpt 2>/dev/null | grep -q 'install ok installed'; then
  echo "[SKIP] ChatGPT Desktop already installed: $(dpkg-query -W -f='${Version}\n' chatgpt)"
  exit 0
fi

ARCH="$(uname -m)"
if [[ "${ARCH}" != "x86_64" ]]; then
  echo "ERROR: Expected x86_64, got ${ARCH}." >&2
  exit 1
fi

# Auto-detect locally downloaded official .deb in ~/Downloads if not passed explicitly.
if [[ -z "${DEB_PATH}" ]]; then
  shopt -s nullglob
  CANDIDATES=("${HOME}/Downloads"/chatgpt*.deb "${HOME}/Downloads"/ChatGPT*.deb)
  shopt -u nullglob
  if [[ "${#CANDIDATES[@]}" -eq 1 ]]; then
    DEB_PATH="${CANDIDATES[0]}"
  elif [[ "${#CANDIDATES[@]}" -gt 1 ]]; then
    echo "Multiple matching .deb files found; pass the exact path as an argument:" >&2
    printf '  %s\n' "${CANDIDATES[@]}" >&2
    exit 1
  fi
fi

if [[ -z "${DEB_PATH}" || ! -f "${DEB_PATH}" ]]; then
  echo "INFO: No local official ChatGPT .deb found."
  echo "Download the official Ubuntu x64 .deb from:"
  echo "  https://learn.chatgpt.com/docs/linux/linux-app"
  echo "Then run:"
  echo "  $0 ~/Downloads/chatgpt_amd64.deb [--sha256 <checksum-file>]"
  [[ "${DRY_RUN}" -eq 1 ]] && exit 0 || exit 1
fi

echo "=== Verifying Official ChatGPT .deb Metadata ==="
DEB_PATH="$(realpath "${DEB_PATH}")"
dpkg-deb -I "${DEB_PATH}" | grep -E '^\s*(Package|Version|Architecture|Maintainer|Description):'
DEB_ARCH="$(dpkg-deb -f "${DEB_PATH}" Architecture)"
if [[ "${DEB_ARCH}" != "amd64" ]]; then
  echo "ERROR: Expected amd64 package, got '${DEB_ARCH}'." >&2
  exit 1
fi

echo "SHA-256 of local package: $(sha256sum "${DEB_PATH}")"
if [[ -n "${SHA_FILE}" && -f "${SHA_FILE}" ]]; then
  (cd "$(dirname "${DEB_PATH}")" && sha256sum -c "$(realpath "${SHA_FILE}")")
  echo "[PASS] SHA-256 checksum verified."
else
  echo "INFO: Compare the SHA-256 above against OpenAI's official download page before approving."
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would run: sudo apt install '${DEB_PATH}' (interactive, no -y)"
  exit 0
fi

read -r -p "Install '${DEB_PATH}' via APT (no auto sign-in, no credential access)? [y/N]: " ans
if [[ "${ans}" != "y" && "${ans}" != "Y" ]]; then
  echo "Cancelled by user."
  exit 0
fi

sudo apt install "${DEB_PATH}"
echo "Installed. Sign in manually inside ChatGPT Desktop when ready."
