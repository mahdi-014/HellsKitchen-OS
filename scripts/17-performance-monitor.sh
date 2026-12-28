#!/usr/bin/env bash
# HellsKitchen OS — Phase 17A: Lightweight Real-World Benchmark Monitor
# Usage:
#   ./17-performance-monitor.sh --idle      # 60s user-prepared idle desktop
#   ./17-performance-monitor.sh --workload  # 60s normal AI multitasking
#   ./17-performance-monitor.sh --battery   # 120s unplugged normal usage
# Zero synthetic stress, zero app launches/closes, zero sudo required.
set -euo pipefail

MODE="${1:-}"
case "${MODE}" in
  --idle)     DURATION=60;  LABEL="idle" ;;
  --workload) DURATION=60;  LABEL="workload" ;;
  --battery)  DURATION=120; LABEL="battery" ;;
  *)
    echo "Usage: $0 [--idle|--workload|--battery]" >&2
    exit 1
    ;;
esac

LOG_DIR="/home/mahdi/Ubuntu-Setup/logs"
mkdir -p "${LOG_DIR}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase17a-${LABEL}-${STAMP}.log"

echo "=== Phase 17A Monitor: ${LABEL} (${DURATION}s, 2s sample interval) ==="
case "${LABEL}" in
  idle)     echo "Prep: Close heavy work windows, leave desktop resting normally." ;;
  workload) echo "Prep: Use your normal AI/dev/browser multitasking workflow." ;;
  battery)  echo "Prep: Unplug AC adapter first, use normal brightness & workflow." ;;
esac
echo "Sampling started (no stress load injected)..."

python3 - "${DURATION}" "${LABEL}" <<'PY' | tee "${OUT}"
import math, os, subprocess, sys, time

duration = int(sys.argv[1])
label = sys.argv[2]
interval = 2

def read_int(path):
    try:
        return int(open(path).read().strip())
    except Exception:
        return None

def cpu_stat():
    vals = list(map(int, open("/proc/stat").readline().split()[1:]))
    idle = vals[3] + vals[4]
    total = sum(vals)
    return idle, total

def mem_avail_mib():
    for line in open("/proc/meminfo"):
        if line.startswith("MemAvailable:"):
            return int(line.split()[1]) / 1024.0
    return 0.0

def swap_used_mib():
    tot = free = 0
    for line in open("/proc/meminfo"):
        if line.startswith("SwapTotal:"): tot = int(line.split()[1])
        elif line.startswith("SwapFree:"): free = int(line.split()[1])
    return (tot - free) / 1024.0

def pkg_temp_c():
    for z in sorted(os.listdir("/sys/class/thermal")):
        tp = f"/sys/class/thermal/{z}/type"
        tv = f"/sys/class/thermal/{z}/temp"
        if os.path.isfile(tp) and open(tp).read().strip() == "x86_pkg_temp":
            v = read_int(tv)
            if v is not None: return v / 1000.0
    return None

def avg_cpu_mhz():
    freqs = []
    for i in range(16):
        p = f"/sys/devices/system/cpu/cpu{i}/cpufreq/scaling_cur_freq"
        if not os.path.isfile(p): break
        v = read_int(p)
        if v is not None: freqs.append(v / 1000.0)
    return sum(freqs) / len(freqs) if freqs else None

def bat_power_w():
    c = read_int("/sys/class/power_supply/BAT0/current_now")
    v = read_int("/sys/class/power_supply/BAT0/voltage_now")
    if c is not None and v is not None:
        return (abs(c) * v) / 1e12
    return None

def shell_rss_mib():
    try:
        out = subprocess.check_output(["ps", "-C", "gnome-shell", "-o", "rss="], text=True).strip()
        return sum(int(x) for x in out.split()) / 1024.0 if out else None
    except Exception:
        return None

def stats(arr):
    if not arr: return "N/A"
    s = sorted(arr)
    avg = sum(s) / len(s)
    p95 = s[min(len(s) - 1, math.ceil(0.95 * len(s)) - 1)]
    return f"avg={avg:.2f}  peak={s[-1]:.2f}  p95={p95:.2f}"

cpus, temps, mhzs, mems, swaps, watts, gshells = [], [], [], [], [], [], []
prev_idle, prev_tot = cpu_stat()
end_t = time.monotonic() + duration

while time.monotonic() < end_t:
    time.sleep(interval)
    cur_idle, cur_tot = cpu_stat()
    dt = cur_tot - prev_tot
    di = cur_idle - prev_idle
    if dt > 0:
        cpus.append(100.0 * (dt - di) / dt)
    prev_idle, prev_tot = cur_idle, cur_tot
    t = pkg_temp_c()
    if t is not None: temps.append(t)
    m = avg_cpu_mhz()
    if m is not None: mhzs.append(m)
    mems.append(mem_avail_mib())
    swaps.append(swap_used_mib())
    w = bat_power_w()
    if w is not None: watts.append(w)
    g = shell_rss_mib()
    if g is not None: gshells.append(g)

print(f"MODE={label} SAMPLES={len(cpus)} DURATION_S={duration}")
print(f"CPU_PCT        : {stats(cpus)}")
print(f"CPU_FREQ_MHZ   : {stats(mhzs)}")
print(f"PKG_TEMP_C     : {stats(temps)}")
print(f"MEM_AVAIL_MIB  : {stats(mems)}")
print(f"SWAP_USED_MIB  : {stats(swaps)}")
print(f"BAT_POWER_W    : {stats(watts)}")
print(f"GNOME_SHELL_MB : {stats(gshells)}")
PY

echo "Saved benchmark log: ${OUT}"
