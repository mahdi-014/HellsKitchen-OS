#!/usr/bin/env bash
# HellsKitchen OS — Phase 13A: Install Missing Core Programming Packages
# Official Ubuntu 26.04 (resolute) repositories ONLY.
# Skips existing tools, runs APT simulation first, interactive [y/N], zero -y.
# Does NOT install Docker, Java, Flutter, Android Studio, DB servers, or ML libs.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

TARGET_PKGS=(
  cmake
  ninja-build
  pkg-config
  python3-venv
  nodejs
  npm
  sqlite3
)

TO_INSTALL=()
ALREADY=()
UNAVAILABLE=()

echo "=== Checking Official Ubuntu 26.04 Repositories ==="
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
echo "=== Note on 'uv' (Python Project Manager) ==="
echo "INFO: 'uv' is NOT packaged in official Ubuntu 26.04 APT repositories."
echo "      Do NOT run unreviewed 'curl | sh' scripts."
echo "      To install uv separately later (with manual review/approval):"
echo "      Download the linux-x86_64 release tarball + .sha256 from:"
echo "      https://github.com/astral-sh/uv/releases"
echo "      Verify with 'sha256sum -c' and place 'uv' in ~/.local/bin/."
echo ""

echo "Already installed : ${#ALREADY[@]}"
echo "Unavailable       : ${#UNAVAILABLE[@]}"
echo "To install        : ${#TO_INSTALL[@]}"

if [[ "${#TO_INSTALL[@]}" -eq 0 ]]; then
  echo "All core APT packages already installed."
  exit 0
fi

echo ""
echo "=== APT Simulation (Dry-Run Safety Check) ==="
SIM_OUT="$(apt-get -s install "${TO_INSTALL[@]}" 2>&1)"
echo "${SIM_OUT}" | grep -E '^(The following|[0-9]+ upgraded)' || true
echo ""
echo "Note: Debian/Ubuntu 'npm' pulls in many small node-* packages (zero removals)."

if echo "${SIM_OUT}" | grep -qE '^Remv '; then
  echo "ERROR: APT simulation proposes removing existing packages. Aborting." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Complete — no packages installed."
  exit 0
fi

echo ""
read -r -p "Install the ${#TO_INSTALL[@]} package(s) above from official Ubuntu repos? [y/N]: " ans
if [[ "${ans}" != "y" && "${ans}" != "Y" ]]; then
  echo "Cancelled by user. Nothing installed."
  exit 0
fi

sudo apt update
sudo apt install "${TO_INSTALL[@]}"

echo ""
echo "Installed. Next (NO sudo):"
echo "  /home/mahdi/Ubuntu-Setup/scripts/13-dev-configure.sh"
echo "  /home/mahdi/Ubuntu-Setup/scripts/13-dev-verify.sh"
