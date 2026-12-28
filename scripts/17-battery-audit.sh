#!/usr/bin/env bash
# HellsKitchen OS — Phase 17A: Read-Only Battery & Power Management Audit
set -uo pipefail

LOG_DIR="/home/mahdi/Ubuntu-Setup/logs"
mkdir -p "${LOG_DIR}"
OUT="${LOG_DIR}/phase17a-battery-$(date +%Y%m%d-%H%M%S).log"

{
  echo "=== Phase 17A Battery & Power Audit ($(date -Is)) ==="
  BAT="/sys/class/power_supply/BAT0"
  if [[ -d "${BAT}" ]]; then
    for k in status capacity capacity_level charge_full_design charge_full charge_now current_now voltage_now cycle_count technology; do
      [[ -r "${BAT}/${k}" ]] && echo "${k}=$(cat "${BAT}/${k}")"
    done
    python3 - <<'PY'
try:
    d = int(open("/sys/class/power_supply/BAT0/charge_full_design").read())
    f = int(open("/sys/class/power_supply/BAT0/charge_full").read())
    print(f"estimated_health_pct={100.0 * f / d:.2f}%")
except Exception:
    print("estimated_health_pct=unverified")
PY
    ls "${BAT}"/charge_control_* >/dev/null 2>&1 && echo "charge_thresholds=supported" || echo "charge_thresholds=unsupported"
  fi
  echo "AC_online=$(cat /sys/class/power_supply/AC/online 2>/dev/null || echo 'unverified')"
  echo "mem_sleep=$(cat /sys/power/mem_sleep 2>/dev/null || echo 'unverified')"
  echo "gpu_gt_cur_freq_mhz=$(cat /sys/class/drm/card1/gt_cur_freq_mhz 2>/dev/null || echo 'unverified')"
  if command -v powerprofilesctl >/dev/null 2>&1 && powerprofilesctl get >/dev/null 2>&1; then
    echo "power_profile=$(powerprofilesctl get)"
  else
    echo "power_profile=unverified (requires host D-Bus)"
  fi
  dpkg-query -W -f='${Package}=${Version}\n' power-profiles-daemon thermald upower tlp tuned auto-cpufreq 2>/dev/null || true
  if command -v upower >/dev/null 2>&1 && upower -e >/dev/null 2>&1; then
    upower -i /org/freedesktop/UPower/devices/battery_BAT0 2>/dev/null | grep -viE 'serial|native-path' || true
  fi
} | tee "${OUT}"

echo "Saved battery audit: ${OUT}"
