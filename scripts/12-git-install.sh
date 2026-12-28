#!/usr/bin/env bash
# HellsKitchen OS — Phase 12A: Install GitHub CLI (gh)
# Official Ubuntu 26.04 (resolute) repository ONLY. No GUIs, no third-party repos, no -y.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if dpkg-query -W -f='${Status}\n' gh 2>/dev/null | grep -q 'install ok installed'; then
  echo "[SKIP] GitHub CLI already installed: $(gh --version | head -n 1)"
  exit 0
fi

CAND="$(apt-cache policy gh 2>/dev/null | awk '/Candidate:/ {print $2}')"
if [[ -z "${CAND}" || "${CAND}" == "(none)" ]]; then
  echo "ERROR: Package 'gh' not available in configured APT repositories." >&2
  exit 1
fi

echo "Found official Ubuntu package: gh (candidate: ${CAND})"
echo "=== APT Simulation ==="
SIM_OUT="$(apt-get -s install gh 2>&1)"
echo "${SIM_OUT}" | grep -E '^(The following|  |[0-9]+ upgraded)'

if echo "${SIM_OUT}" | grep -qE '^Remv '; then
  echo "ERROR: APT simulation proposes removing packages. Aborting." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Complete — no packages installed."
  exit 0
fi

read -r -p "Install GitHub CLI (gh ${CAND}) from official Ubuntu repo? [y/N]: " ans
if [[ "${ans}" != "y" && "${ans}" != "Y" ]]; then
  echo "Cancelled by user. Nothing installed."
  exit 0
fi

sudo apt update
sudo apt install gh
echo "Installed: $(gh --version | head -n 1)"
echo "Next (NO sudo): /home/mahdi/Ubuntu-Setup/scripts/12-git-configure.sh"
