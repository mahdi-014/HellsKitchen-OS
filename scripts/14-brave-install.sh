#!/usr/bin/env bash
# HellsKitchen OS — Phase 14: Install Brave Browser Stable (Official Signed APT Repo)
# Source: https://brave.com/linux/ (DEB822 signed sources + dedicated keyring).
# Zero curl|sh, checks duplicates, interactive [y/N], preserves Firefox & default browser.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if dpkg-query -W -f='${Status}\n' brave-browser 2>/dev/null | grep -q 'install ok installed'; then
  echo "[SKIP] Brave Browser Stable already installed: $(brave-browser --version 2>/dev/null || echo 'installed')"
  exit 0
fi

KEYRING="/usr/share/keyrings/brave-browser-archive-keyring.gpg"
SOURCES="/etc/apt/sources.list.d/brave-browser-release.sources"
KEY_URL="https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg"
SRC_URL="https://brave-browser-apt-release.s3.brave.com/brave-browser.sources"

echo "=== Brave Browser Stable Official APT Setup ==="
echo "Architecture : $(uname -m) (expected: x86_64)"
echo "Keyring      : ${KEYRING}"
echo "Sources      : ${SOURCES}"
echo "Key URL      : ${KEY_URL}"
echo "Sources URL  : ${SRC_URL}"

if [[ "$(uname -m)" != "x86_64" ]]; then
  echo "ERROR: Unsupported architecture $(uname -m)." >&2
  exit 1
fi

# Check for duplicate existing Brave repo entries.
if grep -rn 'brave-browser-apt-release' /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null | grep -vq "${SOURCES}"; then
  echo "WARN: Another Brave repository entry already exists — inspect /etc/apt/sources.list.d/ to avoid duplicates." >&2
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would download Brave GPG keyring -> ${KEYRING}"
  echo "[DRY-RUN] Would download Brave DEB822 source -> ${SOURCES}"
  echo "[DRY-RUN] Would run: sudo apt update && apt-get -s install brave-browser -> interactive install"
  echo "[DRY-RUN] Preserves Firefox, does NOT import history, extensions, or change default browser."
  exit 0
fi

read -r -p "Add official Brave signed APT repo & download keyring? [y/N]: " ans
if [[ "${ans}" != "y" && "${ans}" != "Y" ]]; then
  echo "Cancelled by user."
  exit 0
fi

[[ -f "${KEYRING}" ]] && echo "[OK] Keyring already exists: ${KEYRING}" || sudo curl -fsSLo "${KEYRING}" "${KEY_URL}"
[[ -f "${SOURCES}" ]] && echo "[OK] Sources file already exists: ${SOURCES}" || sudo curl -fsSLo "${SOURCES}" "${SRC_URL}"

sudo apt update
echo "=== APT Simulation ==="
SIM_OUT="$(apt-get -s install brave-browser 2>&1)"
echo "${SIM_OUT}" | grep -E '^(The following|[0-9]+ upgraded)' || true
if echo "${SIM_OUT}" | grep -qE '^Remv '; then
  echo "ERROR: Simulation proposes removing existing packages. Aborting." >&2
  exit 1
fi

read -r -p "Install 'brave-browser' now? [y/N]: " ans2
if [[ "${ans2}" != "y" && "${ans2}" != "Y" ]]; then
  echo "Cancelled by user (repo files left in place)."
  exit 0
fi

sudo apt install brave-browser
echo "Installed: $(brave-browser --version)"
echo "Firefox preserved. Default browser was NOT changed."
echo "Optional (later, if you want Brave default): xdg-settings set default-web-browser brave-browser.desktop"
