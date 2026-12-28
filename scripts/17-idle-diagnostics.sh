#!/usr/bin/env bash
# HellsKitchen OS — Phase 17B: 120s Interval-Based Idle CPU Diagnostics
# - Uses pure /proc/<pid>/stat & /proc/stat deltas (zero ps forks, zero guest double-count).
# - Normalizes CPU% against TOTAL machine capacity (all logical cores = 100%).
# - Measures its OWN CPU overhead separately.
# - Read-only, never terminates processes, never prints cmdline secrets/URLs/tokens.
set -euo pipefail

DURATION=120
if [[ "${1:-}" == "--quick" ]]; then
  DURATION=10
fi

LOG_DIR="/home/mahdi/Ubuntu-Setup/logs"
mkdir -p "${LOG_DIR}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase17b-idle-diag-${STAMP}.log"

echo "=== Phase 17B Interval CPU Diagnostics (${DURATION}s) ==="
echo "Leave the machine untouched during measurement for an accurate idle profile..."

python3 - "${DURATION}" <<'PY' | tee "${OUT}"
import glob, os, sys, time

duration = int(sys.argv[1])
self_pid = os.getpid()
ncpu = os.cpu_count() or 1
clk_tck = os.sysconf("SC_CLK_TCK")

def read_total_cpu():
    # Sum first 8 columns ONLY (user, nice, system, idle, iowait, irq, softirq, steal).
    # Excludes guest (col 8) & guest_nice (col 9) because Linux already includes them in user/nice.
    vals = list(map(int, open("/proc/stat").readline().split()[1:9]))
    idle = vals[3] + vals[4]
    total = sum(vals)
    return idle, total

def classify_group(comm, exe_base):
    low = (exe_base or comm).lower()
    if "brave" in low:           return ("brave-browser", "app")
    if "chatgpt" in low:         return ("chatgpt", "app")
    if "antigravity-app" in low: return ("antigravity-app", "app")
    if "antigravity" in low:     return ("antigravity-ide", "app")
    if "language_server" in low: return ("language_server", "ai-bg")
    if "codex" in low:           return ("codex", "ai-bg")
    if "firefox" in low or "web content" in comm.lower(): return ("firefox", "app")
    if "obsidian" in low:        return ("obsidian", "app")
    if "desktopeditors" in low or "onlyoffice" in low: return ("onlyoffice", "app")
    if "telegram" in low:        return ("telegram", "app")
    if "localsend" in low:       return ("localsend", "app")
    if "gnome-shell" in low:     return ("gnome-shell", "desktop")
    if "ptyxis" in low:          return ("ptyxis", "app")
    if "localsearch" in low or "tracker" in low: return (comm, "indexing")
    if "snap" in low:            return (comm, "update/snap")
    if "apt" in low or "unattended" in low or "fwupd" in low: return (comm, "update")
    return (comm, "system/other")

def snap_procs():
    res = {}
    for pdir in glob.glob("/proc/[0-9]*"):
        try:
            pid = int(os.path.basename(pdir))
            raw = open(f"{pdir}/stat").read()
            rparen = raw.rfind(")")
            comm = raw[raw.find("(") + 1:rparen]
            fields = raw[rparen + 2:].split()
            utime = int(fields[11])
            stime = int(fields[12])
            try:
                exe = os.path.basename(os.readlink(f"{pdir}/exe"))
            except Exception:
                exe = comm
            res[pid] = (utime + stime, comm, exe)
        except Exception:
            continue
    return res

def read_mem_avail_mib():
    for line in open("/proc/meminfo"):
        if line.startswith("MemAvailable:"):
            return int(line.split()[1]) / 1024.0
    return None

def read_temp_c():
    for z in sorted(os.listdir("/sys/class/thermal")):
        tp = f"/sys/class/thermal/{z}/type"
        tv = f"/sys/class/thermal/{z}/temp"
        if os.path.isfile(tp) and open(tp).read().strip() == "x86_pkg_temp":
            try:
                return int(open(tv).read().strip()) / 1000.0
            except Exception:
                return None
    return None

t0 = time.monotonic()
idle0, tot0 = read_total_cpu()
procs0 = snap_procs()
mem0 = read_mem_avail_mib()
temp0 = read_temp_c()

# Single accurate sleep interval (ultra-low monitoring overhead!).
time.sleep(duration)

t1 = time.monotonic()
idle1, tot1 = read_total_cpu()
procs1 = snap_procs()
mem1 = read_mem_avail_mib()
temp1 = read_temp_c()

elapsed = t1 - t0
dt_total = tot1 - tot0
dt_idle = idle1 - idle0
sys_cpu_pct = 100.0 * (dt_total - dt_idle) / dt_total if dt_total > 0 else 0.0

groups = {}
self_pct = 0.0

for pid, (ticks1, comm, exe) in procs1.items():
    if pid not in procs0:
        continue
    dticks = ticks1 - procs0[pid][0]
    if dticks <= 0:
        continue
    # Normalized against TOTAL machine capacity (all logical CPUs = 100%).
    pct = 100.0 * (dticks / clk_tck) / (elapsed * ncpu)
    if pid == self_pid:
        self_pct += pct
        continue
    gname, cat = classify_group(comm, exe)
    entry = groups.setdefault(gname, [0.0, cat, 0])
    entry[0] += pct
    entry[2] += 1

print(f"ELAPSED_S        : {elapsed:.2f} (target {duration}s)")
print(f"LOGICAL_CPUS     : {ncpu}")
print(f"TOTAL_CPU_PCT    : {sys_cpu_pct:.2f}% (of total machine capacity, guest not double-counted)")
print(f"MONITOR_SELF_PCT : {self_pct:.4f}% (own diagnostic overhead)")
if mem0 is not None and mem1 is not None:
    print(f"MEM_AVAIL_MIB    : start={mem0:.1f}  end={mem1:.1f}")
if temp0 is not None and temp1 is not None:
    print(f"PKG_TEMP_C       : start={temp0:.1f}  end={temp1:.1f}")

print("")
print("Top CPU Consumers (interval delta, % of total machine capacity = 100%):")
print(f"  {'GROUP':24s} {'CATEGORY':14s} {'CPU%':>7s} {'PROCS':>6s}")
for gname, (pct, cat, cnt) in sorted(groups.items(), key=lambda x: x[1][0], reverse=True)[:18]:
    print(f"  {gname:24s} {cat:14s} {pct:6.2f}% {cnt:6d}")

cat_totals = {}
for _, (pct, cat, _) in groups.items():
    cat_totals[cat] = cat_totals.get(cat, 0.0) + pct
print("")
print("By Category:")
for cat, pct in sorted(cat_totals.items(), key=lambda x: x[1], reverse=True):
    print(f"  {cat:16s} {pct:6.2f}%")
PY

echo "Saved idle diagnostics log: ${OUT}"
