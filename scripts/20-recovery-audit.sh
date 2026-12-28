#!/usr/bin/env bash
# HellsKitchen OS — Phase 20A Read-Only Recovery Readiness Audit
# Zero sudo. Zero archives created. Zero modifications.
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "============================================================"
echo "HellsKitchen OS — Phase 20A Recovery Readiness Audit"
echo "============================================================"
echo "User / Home : ${USER:-$(id -un)} / ${HOME}"
echo "OS / Kernel : $(. /etc/os-release && echo "${PRETTY_NAME}") / $(uname -r)"
echo "Session     : ${XDG_SESSION_TYPE:-unset} (DBUS: $([[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && echo 'present' || echo 'unset'))"

echo ""
echo "=== 1. Required Backup & Encryption Tools ==="
for t in tar sha256sum rsync gpg python3 gsettings dconf; do
  printf "  %-12s : %s\n" "${t}" "$(command -v "${t}" 2>/dev/null || echo 'MISSING')"
done

echo ""
echo "=== 2. Existing Backups & Timeshift Status ==="
if [[ -d "${REPO_ROOT}/backups" ]]; then
  echo "  Workspace backups size : $(du -sh "${REPO_ROOT}/backups" | awk '{print $1}')"
  echo "  Portable backups count : $(find "${REPO_ROOT}/backups" -maxdepth 1 -name 'portable-*.tar.gz' 2>/dev/null | wc -l)"
fi
echo "  Timeshift installed    : $(command -v timeshift >/dev/null 2>&1 && dpkg-query -W -f='${Version}' timeshift 2>/dev/null || echo 'no')"
echo "  Timeshift config file  : $([[ -f /etc/timeshift/timeshift.json ]] && echo 'present (check snapshots via sudo timeshift --list)' || echo 'absent')"

echo ""
echo "=== 3. Recovery Manifests & Allowlist Check ==="
for f in \
  "${REPO_ROOT}/recovery/setup.sh" \
  "${REPO_ROOT}/recovery/manifests/applications.json" \
  "${REPO_ROOT}/recovery/manifests/modules.json" \
  "${REPO_ROOT}/recovery/manifests/exclusions.txt" \
  "${REPO_ROOT}/recovery/tests/test-recovery.sh"; do
  printf "  [%s] %s\n" "$([[ -e "${f}" ]] && echo 'OK' || echo 'MISSING')" "${f#${REPO_ROOT}/}"
done

echo ""
echo "=== 4. Curated Inventory Snapshot ==="
echo "  Manual APT packages    : $(apt-mark showmanual 2>/dev/null | wc -l)"
echo "  Total dpkg packages    : $(dpkg-query -W 2>/dev/null | wc -l)"
echo "  Snap files on disk     : $(ls -1 /var/lib/snapd/snaps/*.snap 2>/dev/null | wc -l)"
echo "  Third-party APT repos  : $(ls -1 /etc/apt/sources.list.d/ 2>/dev/null | grep -v ubuntu.sources | tr '\n' ' ')"
echo "  Old ~/.local/opt IDE   : $([[ -d "${HOME}/.local/opt/antigravity-ide" ]] && echo "PRESENT ($(du -sh "${HOME}/.local/opt/antigravity-ide" 2>/dev/null | awk '{print $1}') — preserved until backup verified)" || echo 'absent')"

echo ""
echo "=== 5. Zero Changes Made ==="
echo "Next preview: ${REPO_ROOT}/scripts/20-backup.sh --dry-run"
