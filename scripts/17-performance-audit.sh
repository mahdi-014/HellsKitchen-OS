#!/usr/bin/env bash
# HellsKitchen OS — Phase 17A: Comprehensive Read-Only Performance & Resource Audit
# Zero modifications, zero installs, zero stress tests, zero sudo required.
# Saves redacted timestamped report to /home/mahdi/Ubuntu-Setup/logs/.
set -uo pipefail

LOG_DIR="/home/mahdi/Ubuntu-Setup/logs"
mkdir -p "${LOG_DIR}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase17a-audit-${STAMP}.log"

run_audit() {
  echo "================================================================"
  echo "HellsKitchen OS — Phase 17A Performance Audit (Read-Only)"
  echo "Date: $(date -Is)"
  echo "================================================================"

  echo ""
  echo "=== 1. CPU, Scaling, Frequencies & Thermals ==="
  echo "driver   : $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_driver 2>/dev/null || echo 'unverified')"
  echo "pstate   : $(cat /sys/devices/system/cpu/intel_pstate/status 2>/dev/null || echo 'unverified')"
  echo "no_turbo : $(cat /sys/devices/system/cpu/intel_pstate/no_turbo 2>/dev/null || echo 'unverified')"
  echo "governor : $(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo 'unverified')"
  echo "epp      : $(cat /sys/devices/system/cpu/cpu0/cpufreq/energy_performance_preference 2>/dev/null || echo 'unverified')"
  echo "loadavg  : $(cat /proc/loadavg)"
  awk '{printf "cpu%d_mhz=%d ", NR-1, $1/1000} END{print ""}' /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq 2>/dev/null || true
  for z in /sys/class/thermal/thermal_zone*; do
    [[ -r "$z/type" && -r "$z/temp" ]] && printf '  thermal %-18s %s C\n' "$(cat "$z/type"):" "$(awk -v t="$(cat "$z/temp")" 'BEGIN{printf "%.1f", t/1000}')"
  done
  echo "cpu0 core_throttle_count   : $(cat /sys/devices/system/cpu/cpu0/thermal_throttle/core_throttle_count 2>/dev/null || echo 'N/A') (total_ms=$(cat /sys/devices/system/cpu/cpu0/thermal_throttle/core_throttle_total_time_ms 2>/dev/null || echo 'N/A'))"
  echo "cpu0 package_throttle_count: $(cat /sys/devices/system/cpu/cpu0/thermal_throttle/package_throttle_count 2>/dev/null || echo 'N/A') (total_ms=$(cat /sys/devices/system/cpu/cpu0/thermal_throttle/package_throttle_total_time_ms 2>/dev/null || echo 'N/A'))"

  echo ""
  echo "=== 2. Memory, Swap, ZRAM/Zswap & PSI ==="
  free -h
  grep -E '^(AnonPages|Cached|Buffers|Shmem|Slab|SReclaimable|SUnreclaim|KernelStack|PageTables):' /proc/meminfo
  swapon --show 2>/dev/null || true
  grep -E '^(pswpin|pswpout|pgmajfault|oom_kill)' /proc/vmstat 2>/dev/null || true
  sysctl vm.swappiness vm.vfs_cache_pressure vm.dirty_ratio vm.dirty_background_ratio 2>/dev/null || true
  echo "zram     : $(ls /dev/zram* 2>/dev/null || echo 'none')"
  echo "zswap    : $(cat /sys/module/zswap/parameters/enabled 2>/dev/null || echo 'unverified')"
  for p in memory cpu io; do
    [[ -r "/proc/pressure/${p}" ]] && echo "PSI ${p}: $(tr '\n' ' ' < "/proc/pressure/${p}")"
  done

  echo ""
  echo "=== 3. Grouped Application Memory (PSS if readable, else RSS — no cmdline secrets!) ==="
  python3 - <<'PY'
import glob, os
groups = {}
for stat_dir in glob.glob("/proc/[0-9]*"):
    try:
        comm = open(f"{stat_dir}/comm").read().strip()
        # Use exe basename only (never full cmdline, avoids leaking tokens/URLs!)
        try:
            exe = os.path.basename(os.readlink(f"{stat_dir}/exe"))
        except Exception:
            exe = comm
        label = exe.lower()
        if "brave" in label: key = "brave-browser"
        elif "firefox" in label or "web content" in comm.lower(): key = "firefox"
        elif "antigravity-app" in label: key = "antigravity-app"
        elif "antigravity" in label: key = "antigravity-ide"
        elif "chatgpt" in label: key = "chatgpt"
        elif "obsidian" in label: key = "obsidian"
        elif "desktopeditors" in label or "onlyoffice" in label: key = "onlyoffice"
        elif "telegram" in label: key = "telegram"
        elif "gnome-shell" in label: key = "gnome-shell"
        elif "ptyxis" in label: key = "ptyxis"
        else: key = comm
        kb = 0
        src = "rss"
        try:
            with open(f"{stat_dir}/smaps_rollup") as f:
                for line in f:
                    if line.startswith("Pss:"):
                        kb = int(line.split()[1]); src = "pss"; break
        except Exception:
            with open(f"{stat_dir}/status") as f:
                for line in f:
                    if line.startswith("VmRSS:"):
                        kb = int(line.split()[1]); break
        if kb > 0:
            g = groups.setdefault(key, [0, 0, src])
            g[0] += kb; g[1] += 1
    except Exception:
        continue
for name, (kb, cnt, src) in sorted(groups.items(), key=lambda x: x[1][0], reverse=True)[:15]:
    print(f"  {name:24s} {kb/1024:7.1f} MiB ({src}, {cnt} proc)")
PY

  echo ""
  echo "=== 4. Top CPU Processes (comm only, redacted) ==="
  ps -eo pcpu,pmem,rss,comm --sort=-pcpu 2>/dev/null | head -n 12 || true

  echo ""
  echo "=== 5. Boot, Services, Timers & Autostart (Host Only) ==="
  if command -v systemd-analyze >/dev/null 2>&1 && systemctl --version >/dev/null 2>&1; then
    systemd-analyze 2>&1 || echo "systemd-analyze unavailable in sandbox"
    echo "--- Top 10 blame ---"
    systemd-analyze blame --no-pager 2>&1 | head -n 10 || true
    echo "--- Failed system units ---"
    systemctl --failed --no-pager 2>&1 || true
    echo "--- Failed user units ---"
    systemctl --user --failed --no-pager 2>&1 || true
    echo "--- systemd-oomd ---"
    systemctl is-active systemd-oomd 2>&1 || true
  fi
  echo "User autostart entries: $(ls -1 "${HOME}/.config/autostart" 2>/dev/null | tr '\n' ' ' || echo 'none')"
  echo "System autostart count: $(ls -1 /etc/xdg/autostart/ 2>/dev/null | wc -l)"

  echo ""
  echo "=== 6. GNOME, Extensions & Graphics ==="
  if command -v gnome-extensions >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "Enabled extensions:"
    gnome-extensions list --enabled 2>/dev/null | sed 's/^/  - /'
    echo "enable-animations: $(gsettings get org.gnome.desktop.interface enable-animations 2>/dev/null || echo 'N/A')"
    echo "JS/blur errors   : $(journalctl --user -b --no-pager 2>/dev/null | grep -ciE 'blur-my-shell.*(error|exception)|JS ERROR' || echo 'N/A')"
  else
    echo "GNOME D-Bus unavailable in this environment (run on host for live extension/JS metrics)."
  fi
  echo "GPU gt_cur_freq_mhz: $(cat /sys/class/drm/card1/gt_cur_freq_mhz 2>/dev/null || echo 'unverified')"
  if command -v vainfo >/dev/null 2>&1 && [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    vainfo 2>&1 | grep -E 'Driver version|VA-API version' | head -n 3 || true
  fi
}

run_audit | tee "${OUT}"
echo ""
echo "Saved redacted audit log: ${OUT}"
