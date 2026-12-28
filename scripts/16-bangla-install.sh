#!/usr/bin/env bash
# HellsKitchen OS — Phase 16: Install Official ibus-avro ONLY
# - Official Ubuntu 26.04 (resolute) repo ONLY. Zero PPAs, zero remote scripts, zero fcitx.
# - Both Noto Sans Bengali and Noto Serif Bengali are ALREADY installed (no font pkg needed!).
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if dpkg-query -W -f='${Status}\n' ibus-avro 2>/dev/null | grep -q 'install ok installed'; then
  echo "[SKIP] ibus-avro already installed: $(dpkg-query -W -f='${Version}' ibus-avro)"
  exit 0
fi

# Safety check: ensure fcitx5 is not installed alongside IBus.
if dpkg-query -W -f='${Status}\n' fcitx5 2>/dev/null | grep -q 'install ok installed'; then
  echo "ERROR: fcitx5 is installed. Avoid running multiple IM frameworks alongside IBus." >&2
  exit 1
fi

CAND="$(apt-cache policy ibus-avro 2>/dev/null | awk '/Candidate:/ {print $2}')"
if [[ -z "${CAND}" || "${CAND}" == "(none)" ]]; then
  echo "ERROR: ibus-avro not found in configured official APT repositories." >&2
  exit 1
fi

echo "Found official Ubuntu package: ibus-avro (candidate: ${CAND})"
echo "Installed size: $(apt-cache show ibus-avro | awk '/^Installed-Size:/ {print $2 " kB"; exit}')"
echo "Bengali fonts: Noto Sans Bengali & Noto Serif Bengali already installed (zero extra font pkgs needed)."

echo ""
echo "=== APT Simulation ==="
SIM_OUT="$(apt-get -s install ibus-avro 2>&1)"
echo "${SIM_OUT}" | grep -E '^(The following|[0-9]+ upgraded)' || true
if echo "${SIM_OUT}" | grep -qE '^Remv '; then
  echo "ERROR: Simulation proposes removing existing packages. Aborting." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Complete — no packages installed."
  exit 0
fi

read -r -p "Install 'ibus-avro' (${CAND}) from official Ubuntu repo? [y/N]: " ans
[[ "${ans}" == "y" || "${ans}" == "Y" ]] || { echo "Cancelled."; exit 0; }

sudo apt update
sudo apt install ibus-avro

echo ""
echo "Installed! Next (NO sudo):"
echo "  /home/mahdi/Ubuntu-Setup/scripts/16-bangla-configure.sh"
