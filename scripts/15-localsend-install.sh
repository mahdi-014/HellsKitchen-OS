#!/usr/bin/env bash
# HellsKitchen OS — Phase 15: LocalSend Installer (.deb amd64)
# Source: https://localsend.org/download
# Does NOT enable autostart, does NOT modify UFW/firewall rules (documented in LOCALSEND_GUIDE.md).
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

if dpkg-query -W -f='${Status}\n' localsend 2>/dev/null | grep -q 'install ok installed'; then
  echo "[SKIP] LocalSend already installed: $(dpkg-query -W -f='${Version}' localsend)"
  exit 0
fi

[[ "$(uname -m)" == "x86_64" ]] || { echo "ERROR: Expected x86_64 architecture." >&2; exit 1; }

if [[ -z "${DEB_PATH}" ]]; then
  shopt -s nullglob
  CANDS=("${HOME}/Downloads"/LocalSend*.deb "${HOME}/Downloads"/localsend*.deb)
  shopt -u nullglob
  [[ "${#CANDS[@]}" -eq 1 ]] && DEB_PATH="${CANDS[0]}"
fi

if [[ -z "${DEB_PATH}" || ! -f "${DEB_PATH}" ]]; then
  echo "INFO: No local LocalSend .deb found."
  echo "Download the official Linux x64 .deb from:"
  echo "  https://localsend.org/download"
  echo "Then run: $0 ~/Downloads/LocalSend-*-linux-x86-64.deb [--sha256 <file>]"
  [[ "${DRY_RUN}" -eq 1 ]] && exit 0 || exit 1
fi

DEB_PATH="$(realpath "${DEB_PATH}")"
dpkg-deb -I "${DEB_PATH}" | grep -E '^\s*(Package|Version|Architecture|Installed-Size):'
[[ "$(dpkg-deb -f "${DEB_PATH}" Architecture)" == "amd64" ]] || { echo "ERROR: Expected amd64 .deb." >&2; exit 1; }
echo "SHA-256: $(sha256sum "${DEB_PATH}")"
[[ -n "${SHA_FILE}" && -f "${SHA_FILE}" ]] && (cd "$(dirname "${DEB_PATH}")" && sha256sum -c "$(realpath "${SHA_FILE}")")

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would run: sudo apt install '${DEB_PATH}' (interactive, no -y)"
  echo "[DRY-RUN] Firewall untouched (LocalSend uses TCP/UDP 53317 — see docs/LOCALSEND_GUIDE.md)."
  exit 0
fi

read -r -p "Install LocalSend from '${DEB_PATH}'? [y/N]: " ans
[[ "${ans}" == "y" || "${ans}" == "Y" ]] || { echo "Cancelled."; exit 0; }
sudo apt install "${DEB_PATH}"
echo "Installed. In LocalSend Settings: keep 'Quick Save' OFF (require confirmation) & 'Autostart' OFF."
echo "Firewall NOT modified (port 53317 TCP/UDP documented in docs/LOCALSEND_GUIDE.md)."
