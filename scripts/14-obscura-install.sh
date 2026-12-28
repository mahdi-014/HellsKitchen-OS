#!/usr/bin/env bash
# HellsKitchen OS — Phase 14B: Obscura Headless Browser Installer
# Official Repo: https://github.com/h4ckf0r0day/obscura
# Explicitly authorized exception to on-demand dev policy.
# - Uses standard precompiled Linux x86_64 rendering tarball (NOT -no-render, NOT -stealth).
# - Verifies SHA-256 checksum before installing (REFUSES unverified binary!).
# - Installs user-level ONLY to ~/.local/bin/obscura.
# - Zero Rust/Cargo/Node/Python, zero default browser, zero dock icon, zero daemon/autostart.
set -euo pipefail

DRY_RUN=0
LOCAL_TAR=""
EXPECTED_SHA=""
INSTALL_DIR="${HOME}/.local/bin"
DEST="${INSTALL_DIR}/obscura"

while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --file)    LOCAL_TAR="${2:-}"; shift 2 ;;
    --sha256)  EXPECTED_SHA="${2:-}"; shift 2 ;;
    *) echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Install Obscura user-level only (do NOT run as root/sudo)." >&2
  exit 1
fi

if [[ "$(uname -m)" != "x86_64" ]]; then
  echo "ERROR: Expected x86_64 Linux, got $(uname -m)." >&2
  exit 1
fi

if [[ -x "${DEST}" ]]; then
  echo "[SKIP] Obscura already installed at ${DEST}: $("${DEST}" --version 2>&1 || echo 'present')"
  exit 0
fi

RELEASE_URL="https://github.com/h4ckf0r0day/obscura/releases/latest/download/obscura-x86_64-linux.tar.gz"
RELEASES_PAGE="https://github.com/h4ckf0r0day/obscura/releases"

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Source      : ${RELEASE_URL}"
  echo "[DRY-RUN] Variant     : standard precompiled Linux x86_64 (rendering enabled, NO stealth)"
  echo "[DRY-RUN] Destination : ${DEST}"
  echo "[DRY-RUN] Integrity   : Requires published SHA-256 check via --sha256 <hash> or release checksum file"
  echo "[DRY-RUN] No Rust/Cargo/Node/Python, no daemon, no dock icon, no default browser change."
  exit 0
fi

TMP_DIR="$(mktemp -d /tmp/hk-obscura-XXXXXX)"
trap 'rm -rf "${TMP_DIR}"' EXIT

if [[ -n "${LOCAL_TAR}" ]]; then
  [[ -f "${LOCAL_TAR}" ]] || { echo "ERROR: File not found: ${LOCAL_TAR}" >&2; exit 1; }
  TAR_FILE="$(realpath "${LOCAL_TAR}")"
  echo "Using local archive: ${TAR_FILE}"
else
  TAR_FILE="${TMP_DIR}/obscura-x86_64-linux.tar.gz"
  echo "Downloading official release archive from GitHub..."
  echo "  ${RELEASE_URL}"
  curl -fL --progress-bar -o "${TAR_FILE}" "${RELEASE_URL}"
fi

ACTUAL_SHA="$(sha256sum "${TAR_FILE}" | awk '{print $1}')"
echo "Archive size   : $(du -h "${TAR_FILE}" | awk '{print $1}')"
echo "Actual SHA-256 : ${ACTUAL_SHA}"

if [[ -z "${EXPECTED_SHA}" ]]; then
  echo ""
  echo "INTEGRITY CHECK REQUIRED:"
  echo "Open the official release page and copy the published SHA-256 for obscura-x86_64-linux.tar.gz:"
  echo "  ${RELEASES_PAGE}"
  read -r -p "Paste published SHA-256 hash to verify (blank to abort): " EXPECTED_SHA
fi

EXPECTED_SHA="$(echo "${EXPECTED_SHA}" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
if [[ -z "${EXPECTED_SHA}" || "${ACTUAL_SHA}" != "${EXPECTED_SHA}" ]]; then
  echo "ERROR: SHA-256 mismatch or missing! Refusing to install unverified binary." >&2
  exit 1
fi
echo "[PASS] SHA-256 verified against published checksum."

tar -xzf "${TAR_FILE}" -C "${TMP_DIR}"
BIN_FOUND="$(find "${TMP_DIR}" -maxdepth 2 -type f -name 'obscura' | head -n 1)"
if [[ -z "${BIN_FOUND}" ]]; then
  echo "ERROR: 'obscura' binary not found inside archive." >&2
  exit 1
fi

mkdir -p "${INSTALL_DIR}"
install -m 755 "${BIN_FOUND}" "${DEST}"

echo "Installed cleanly to : ${DEST}"
echo "Installed size       : $(du -h "${DEST}" | awk '{print $1}')"
echo "Version              : $("${DEST}" --version 2>&1 || echo 'check manually')"
echo "Next: /home/mahdi/Ubuntu-Setup/scripts/14-obscura-verify.sh"
