#!/usr/bin/env bash
# HellsKitchen OS — Phase 11A: Install Terminal Developer Packages
# Official Ubuntu 26.04 (resolute) repositories ONLY.
# Zero third-party repos, zero remote scripts, zero Oh My Zsh, no -y auto-confirm.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

TARGET_PKGS=(
  zsh
  zsh-autosuggestions
  zsh-syntax-highlighting
  starship
  zoxide
  fzf
  ripgrep
  bat
  btop
)

TO_INSTALL=()
ALREADY=()
UNAVAILABLE=()

echo "=== Checking Official Ubuntu Repository Availability ==="
for pkg in "${TARGET_PKGS[@]}"; do
  if dpkg-query -W -f='${Status}\n' "${pkg}" 2>/dev/null | grep -q 'install ok installed'; then
    ALREADY+=("${pkg}")
    echo "[SKIP] Already installed: ${pkg}"
  else
    cand="$(apt-cache policy "${pkg}" 2>/dev/null | awk '/Candidate:/ {print $2}')"
    if [[ -z "${cand}" || "${cand}" == "(none)" ]]; then
      UNAVAILABLE+=("${pkg}")
      echo "[UNAVAILABLE] ${pkg}"
    else
      TO_INSTALL+=("${pkg}")
      echo "[QUEUE] ${pkg} (candidate: ${cand})"
    fi
  fi
done

echo ""
echo "Already installed : ${#ALREADY[@]}"
echo "Unavailable       : ${#UNAVAILABLE[@]}"
echo "To install        : ${#TO_INSTALL[@]}"

if [[ "${#TO_INSTALL[@]}" -eq 0 ]]; then
  echo "Nothing to install — proceed to ./scripts/11-terminal-configure.sh"
  exit 0
fi

echo ""
echo "=== APT Simulation (Dry-Run Safety Check) ==="
SIM_OUT="$(apt-get -s install "${TO_INSTALL[@]}" 2>&1)"
echo "${SIM_OUT}" | grep -E '^(The following|  |[0-9]+ upgraded)'

if echo "${SIM_OUT}" | grep -qE '^Remv '; then
  echo "ERROR: APT simulation proposes removing existing packages. Aborting for safety." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo ""
  echo "[DRY-RUN] Complete — no packages installed."
  exit 0
fi

echo ""
read -r -p "Install the ${#TO_INSTALL[@]} package(s) above from official Ubuntu repos? [y/N]: " ans
if [[ "${ans}" != "y" && "${ans}" != "Y" ]]; then
  echo "Cancelled by user. No packages installed."
  exit 0
fi

sudo apt update
sudo apt install "${TO_INSTALL[@]}"

echo ""
echo "Installation complete. Next step (NO sudo):"
echo "  /home/mahdi/Ubuntu-Setup/scripts/11-terminal-configure.sh"
