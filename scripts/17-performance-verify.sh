#!/usr/bin/env bash
# HellsKitchen OS — Phase 17B: Preserved Defaults & Accurate Health Verifier
# Strictly read-only — verifies no unintended tweaks, extra daemons, or regressions.
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Preserved Memory & Storage Defaults ==="
[[ "$(sysctl -n vm.swappiness)" == "60" ]] && ok "vm.swappiness = 60 (default)" || bad "vm.swappiness altered"
[[ "$(sysctl -n vm.vfs_cache_pressure)" == "100" ]] && ok "vm.vfs_cache_pressure = 100 (default)" || bad "vfs_cache_pressure altered"
[[ -z "$(ls /dev/zram* 2>/dev/null || true)" ]] && ok "No ZRAM configured (unnecessary today)" || warn "ZRAM device present"
[[ "$(cat /sys/module/zswap/parameters/enabled 2>/dev/null || echo 'N')" == "N" ]] && ok "Zswap disabled (default)" || warn "Zswap enabled"
swapon --show 2>/dev/null | grep -q '/swap.img' && ok "4GB /swap.img active" || bad "/swap.img missing"
grep -q '\[mq-deadline\]' /sys/block/sda/queue/scheduler 2>/dev/null && ok "SATA SSD scheduler = mq-deadline" || warn "SSD scheduler changed"

echo ""
echo "=== 2. Preserved Power & Thermal Stack ==="
dpkg-query -W -f='${Status}\n' power-profiles-daemon 2>/dev/null | grep -q 'install ok installed' && ok "power-profiles-daemon installed" || bad "power-profiles-daemon missing"
dpkg-query -W -f='${Status}\n' thermald 2>/dev/null | grep -q 'install ok installed' && ok "thermald installed" || bad "thermald missing"
! dpkg-query -W -f='${Status}\n' tlp 2>/dev/null | grep -q 'install ok installed' && ok "No conflicting TLP installed" || bad "TLP installed!"
! dpkg-query -W -f='${Status}\n' auto-cpufreq 2>/dev/null | grep -q 'install ok installed' && ok "No conflicting auto-cpufreq installed" || bad "auto-cpufreq installed!"
[[ "$(cat /sys/devices/system/cpu/intel_pstate/no_turbo 2>/dev/null)" == "0" ]] && ok "Turbo Boost preserved (no_turbo=0)" || bad "Turbo Boost disabled!"

echo ""
echo "=== 3. Preserved Security & Project State ==="
grep -qx 'ENABLED=yes' /etc/ufw/ufw.conf 2>/dev/null && ok "UFW ENABLED=yes preserved" || warn "UFW ENABLED != yes"
[[ "$(cat /proc/sys/kernel/tainted 2>/dev/null)" == "0" ]] && ok "Kernel untainted (0)" || warn "Kernel tainted"
grep -qv 'mitigations=off' /proc/cmdline && ok "CPU mitigations intact" || bad "mitigations=off detected!"
[[ "$(cat /sys/class/power_supply/AC/online 2>/dev/null)" == "1" ]] \
  && echo "[INFO] Power state: On AC (power draw N/A on AC)" \
  || echo "[INFO] Power state: Discharging on battery"
echo "[INFO] PSI memory: $(head -n 1 /proc/pressure/memory 2>/dev/null || echo 'N/A')"
echo "[INFO] PSI io    : $(head -n 1 /proc/pressure/io 2>/dev/null || echo 'N/A')"

echo ""
echo "=== 4. Accurate Mini Snapshot (No Guest Double-Count, Proper Labels) ==="
python3 - <<'PY'
import os, time
def cpu_s():
    v = list(map(int, open("/proc/stat").readline().split()[1:9]))
    return v[3] + v[4], sum(v)
i0, t0 = cpu_s()
time.sleep(2.0)
i1, t1 = cpu_s()
dt = t1 - t0
print(f"[INFO] 2s CPU utilization (total cap): {100.0 * (dt - (i1 - i0)) / dt:.2f}%")
for k in ("MemAvailable", "SwapTotal", "SwapFree"):
    for line in open("/proc/meminfo"):
        if line.startswith(k + ":"):
            print(f"[INFO] {k:14s}: {int(line.split()[1]) / 1024.0:.1f} MiB")
PY

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
