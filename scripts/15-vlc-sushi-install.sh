#!/usr/bin/env bash
# HellsKitchen OS — Phase 15: Install VLC Media Player & GNOME Sushi (Official Ubuntu APT)
# No third-party codec repos, no -y auto-confirm, preserves PipeWire & file associations.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

TO_INSTALL=()
for pkg in vlc gnome-sushi; do
  if dpkg-query -W -f='${Status}\n' "${pkg}" 2>/dev/null | grep -q 'install ok installed'; then
    echo "[SKIP] Already installed: ${pkg}"
  else
    cand="$(apt-cache policy "${pkg}" 2>/dev/null | awk '/Candidate:/ {print $2}')"
    if [[ -n "${cand}" && "${cand}" != "(none)" ]]; then
      echo "[QUEUE] ${pkg} (candidate: ${cand})"
      TO_INSTALL+=("${pkg}")
    else
      echo "[UNAVAILABLE] ${pkg}"
    fi
  fi
done

if [[ "${#TO_INSTALL[@]}" -eq 0 ]]; then
  echo "Nothing to install."
  exit 0
fi

echo ""
echo "=== APT Simulation ==="
SIM_OUT="$(apt-get -s install "${TO_INSTALL[@]}" 2>&1)"
echo "${SIM_OUT}" | grep -E '^(The following|[0-9]+ upgraded)' || true
if echo "${SIM_OUT}" | grep -qE '^Remv '; then
  echo "ERROR: Simulation proposes removing existing packages. Aborting." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Complete — no packages installed."
  exit 0
fi

read -r -p "Install ${TO_INSTALL[*]} from official Ubuntu repos? [y/N]: " ans
[[ "${ans}" == "y" || "${ans}" == "Y" ]] || { echo "Cancelled."; exit 0; }
sudo apt update
sudo apt install "${TO_INSTALL[@]}"
echo "Installed. Test Sushi inside Nautilus by selecting a file and pressing Space."
echo "PipeWire, audio settings, and default media associations preserved untouched."
