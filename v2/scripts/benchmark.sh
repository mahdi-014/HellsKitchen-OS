#!/usr/bin/env bash
# HellsKitchen OS 2.0 — Reproducible Performance Benchmark (Read-Only)
# Measures real CPU, GNOME Shell RSS/CPU, RAM (used vs available), thermals, and battery.
# Never fabricates numbers; prints raw timestamped values for comparison.
#
# Usage: ./v2/scripts/benchmark.sh <label> [seconds=15]
set -euo pipefail

LABEL="${1:-snapshot}"
SECONDS_SAMPLE="${2:-15}"

echo "=== HellsKitchen OS 2.0 Benchmark: ${LABEL} ==="
echo "Timestamp       : $(date -Is)"
echo "Sample duration : ${SECONDS_SAMPLE}s"

if [[ -x "${HOME}/.local/bin/hk-mode" ]]; then
  echo "Active hk-mode  : $(cat "${XDG_STATE_HOME:-${HOME}/.local/state}/hellskitchen-v2/current-mode" 2>/dev/null || echo pre-v2)"
fi
echo "Power profile   : $(powerprofilesctl get 2>/dev/null || echo unknown)"

# CPU busy % over SECONDS_SAMPLE via /proc/stat
read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat
tot1=$((u1 + n1 + s1 + i1 + w1 + q1 + sq1 + st1))
idle1=$((i1 + w1))

gs_pid="$(pgrep -xo gnome-shell 2>/dev/null || echo '')"
gs_jiff1=0
if [[ -n "${gs_pid}" && -r "/proc/${gs_pid}/stat" ]]; then
  gs_jiff1="$(awk '{print $14+$15}' "/proc/${gs_pid}/stat" 2>/dev/null || echo 0)"
fi

sleep "${SECONDS_SAMPLE}"

read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat
tot2=$((u2 + n2 + s2 + i2 + w2 + q2 + sq2 + st2))
idle2=$((i2 + w2))
dt=$((tot2 - tot1))
di=$((idle2 - idle1))
cpu_pct="$(awk -v dt="${dt}" -v di="${di}" 'BEGIN { if (dt>0) printf "%.2f", (dt-di)*100/dt; else print "0.00" }')"

gs_cpu="N/A"
gs_rss_mib="N/A"
if [[ -n "${gs_pid}" && -r "/proc/${gs_pid}/stat" ]]; then
  gs_jiff2="$(awk '{print $14+$15}' "/proc/${gs_pid}/stat" 2>/dev/null || echo 0)"
  clk="$(getconf CLK_TCK 2>/dev/null || echo 100)"
  gs_cpu="$(awk -v d="$((gs_jiff2 - gs_jiff1))" -v s="${SECONDS_SAMPLE}" -v c="${clk}" 'BEGIN { printf "%.2f", (d/c)*100/s }')"
  gs_rss_mib="$(awk '/^VmRSS:/ { printf "%.1f", $2/1024 }' "/proc/${gs_pid}/status" 2>/dev/null || echo N/A)"
fi

echo "System CPU avg  : ${cpu_pct}%"
echo "gnome-shell CPU : ${gs_cpu}% (of 1 core)"
echo "gnome-shell RSS : ${gs_rss_mib} MiB"
echo "--- Memory (MiB) ---"
free -m | awk 'NR==1 || NR==2 || NR==3'
echo "--- Thermals (C) ---"
for z in /sys/class/thermal/thermal_zone*; do
  [[ -r "${z}/type" && -r "${z}/temp" ]] || continue
  t="$(awk -v v="$(cat "${z}/temp")" 'BEGIN { printf "%.1f", v/1000 }')"
  echo "  $(cat "${z}/type"): ${t} C"
done
echo "--- Battery ---"
upower -i /org/freedesktop/UPower/devices/battery_BAT0 2>/dev/null | grep -E 'state|percentage|energy-rate|capacity:' || echo "  (unavailable)"
