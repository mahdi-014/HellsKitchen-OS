#!/usr/bin/env bash
# HellsKitchen OS — Phase 17A: Read-Only Storage & Cache Audit
# Never deletes files, never runs TRIM, never reads personal/cache file contents.
set -uo pipefail

LOG_DIR="/home/mahdi/Ubuntu-Setup/logs"
mkdir -p "${LOG_DIR}"
OUT="${LOG_DIR}/phase17a-storage-$(date +%Y%m%d-%H%M%S).log"

{
  echo "=== Phase 17A Storage & SSD Audit ($(date -Is)) ==="
  lsblk -o NAME,SIZE,TYPE,TRAN,ROTA,MODEL /dev/sda 2>/dev/null || lsblk -o NAME,SIZE,TYPE,TRAN,ROTA,MODEL
  echo "scheduler=$(cat /sys/block/sda/queue/scheduler 2>/dev/null || echo 'unverified')"
  df -hT / /etc 2>/dev/null | sort -u
  echo "mount_opts=$(findmnt -no OPTIONS / 2>/dev/null || findmnt -no OPTIONS /etc 2>/dev/null || echo 'unverified')"
  if command -v systemctl >/dev/null 2>&1 && systemctl status fstrim.timer >/dev/null 2>&1; then
    echo "fstrim.timer: $(systemctl is-enabled fstrim.timer 2>/dev/null) / $(systemctl is-active fstrim.timer 2>/dev/null)"
    systemctl list-timers fstrim.timer --no-pager 2>/dev/null || true
  else
    ls -la /etc/systemd/system/timers.target.wants/fstrim.timer 2>/dev/null || echo "fstrim.timer: unverified"
  fi
  echo "--- Cache / System Sizes (no contents read) ---"
  du -sh /var/cache/apt/archives /var/lib/snapd/snaps /var/log/journal 2>/dev/null || true
  [[ -d "${HOME}/.cache" ]] && du -sh "${HOME}/.cache" 2>/dev/null || true
  [[ -d /timeshift ]] && du -sh /timeshift 2>/dev/null || echo "/timeshift: requires sudo or not mounted"
  echo "--- Snap Files ---"
  ls -1 /var/lib/snapd/snaps/*.snap 2>/dev/null | xargs -r -n1 basename | sort || true
  echo "--- Optional Host Sudo Health Check (not run automatically) ---"
  echo "  sudo smartctl -H -A /dev/sda"
  echo "  sudo du -sh /timeshift/snapshots/*"
} | tee "${OUT}"

echo "Saved storage audit: ${OUT}"
