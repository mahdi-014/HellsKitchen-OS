#!/usr/bin/env bash
# HellsKitchen OS — Phase 15: Obsidian Installer (.deb amd64)
# Source: https://obsidian.md/download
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

if dpkg-query -W -f='${Status}\n' obsidian 2>/dev/null | grep -q 'install ok installed'; then
  echo "[SKIP] Obsidian already installed: $(dpkg-query -W -f='${Version}' obsidian)"
  exit 0
fi

[[ "$(uname -m)" == "x86_64" ]] || { echo "ERROR: Expected x86_64 architecture." >&2; exit 1; }

if [[ -z "${DEB_PATH}" ]]; then
  shopt -s nullglob
  CANDS=("${HOME}/Downloads"/obsidian*.deb "${HOME}/Downloads"/Obsidian*.deb)
  shopt -u nullglob
  [[ "${#CANDS[@]}" -eq 1 ]] && DEB_PATH="${CANDS[0]}"
fi

if [[ -z "${DEB_PATH}" || ! -f "${DEB_PATH}" ]]; then
  echo "INFO: No local Obsidian .deb found."
  echo "Download the official Linux x64 .deb from:"
  echo "  https://obsidian.md/download"
  echo "Then run: $0 ~/Downloads/obsidian_*_amd64.deb [--sha256 <file>]"
  [[ "${DRY_RUN}" -eq 1 ]] && exit 0 || exit 1
fi

DEB_PATH="$(realpath "${DEB_PATH}")"
dpkg-deb -I "${DEB_PATH}" | grep -E '^\s*(Package|Version|Architecture|Installed-Size):'
[[ "$(dpkg-deb -f "${DEB_PATH}" Architecture)" == "amd64" ]] || { echo "ERROR: Expected amd64 .deb." >&2; exit 1; }
echo "SHA-256: $(sha256sum "${DEB_PATH}")"
[[ -n "${SHA_FILE}" && -f "${SHA_FILE}" ]] && (cd "$(dirname "${DEB_PATH}")" && sha256sum -c "$(realpath "${SHA_FILE}")")

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would run: sudo apt install '${DEB_PATH}' (interactive, no -y)"
  exit 0
fi

read -r -p "Install Obsidian from '${DEB_PATH}'? [y/N]: " ans
[[ "${ans}" == "y" || "${ans}" == "Y" ]] || { echo "Cancelled."; exit 0; }
sudo apt install "${DEB_PATH}"
echo "Installed. Next: /home/mahdi/Ubuntu-Setup/scripts/15-obsidian-vault.sh"
