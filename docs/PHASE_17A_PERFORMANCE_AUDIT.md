# Phase 17A — Performance, Battery & Resource Audit (Read-Only)

**Date:** 2026-12-27 (+06:00)  
**Mode:** Strictly read-only — **zero modifications, zero installs, zero service changes, zero stress tests.**  
**Confirmed Security Milestone Recorded:** UFW enabled manually (**`PASS=6 FAIL=0 WARN=0`**, incoming `deny`, outgoing `allow`, routed disabled, logging `low`, zero LocalSend exception). Intel GDS remains unresolved. Phase 13 and Clipboard Indicator remain **deferred**.

---

## 1. Sandbox-Verified Measurements vs Host-Pending Checks

| Area | Sandbox-Verified Fact | Host-Pending Verification |
| :--- | :--- | :--- |
| **CPU & Scaling** | `intel_pstate` (`active`), `no_turbo=0`, `governor=powersave`, `epp=balance_performance`, ~`3.0 GHz` active, `loadavg 1.44 1.30 1.34` | Multi-sample idle vs workload % via `17-performance-monitor.sh` |
| **Thermals & Throttling** | `x86_pkg_temp 63°C`, `acpitz 61°C`, `pch_cannonlake 47°C`, `iwlwifi_1 34°C`; brief turbo throttle counts (`cpu0 core=1063`, `pkg=1170`, **`total_time_ms=2 ms`**!) | Sustained workload temp & throttle delta |
| **Memory & Pressure** | `MemTotal 14.81 GiB`, **`MemAvailable 9.34 GiB`**, `AnonPages 3.31 GiB`, `Cached 8.49 GiB` (healthy cache!), `SwapUsed 152 KiB` / `4.0 GiB`, `oom_kill=0`, **PSI memory `0.00`/`0.00`**, `zram=none`, `zswap=N` | Grouped multiprocess **PSS** across live host apps |
| **Battery & Power** | **`70.08%` health** (`2,225 / 3,175 mAh`), `charge_thresholds=unsupported`, `AC_online=1`, `power-profiles-daemon 0.30-2`, `thermald 2.5.11`, no `tlp` | Live unplugged wattage (`17-performance-monitor.sh --battery`), active `powerprofilesctl get`, `mem_sleep` |
| **Storage & Caches** | `WALTON WS151` SATA SSD (`mq-deadline`), **`33G` used / `411G` free (`8%`)**, `fstrim.timer` enabled, APT archives `241M`, snaps `1.7G` (3 superseded revisions), journal `17M` | Last TRIM time, `sudo smartctl -H -A /dev/sda`, exact `/timeshift` size |
| **GNOME & GPU** | Pre-blur `gnome-shell` RSS `359,276 KB` vs post-blur `361,528 KB` (**`+2.2 MiB` static blur overhead!**); GPU `gt_cur_freq_mhz` `550–833 MHz` | Live host `gnome-shell` RSS, `journalctl --user` JS errors, `systemd-analyze`, `systemd-oomd`, failed units |

---

## 2. Boot & Background Service Classification *(Based on Phase 01 & Current Audit)*

| Class | Examples | Action |
| :--- | :--- | :--- |
| **A. Required System** | `systemd-journald`, `dbus`, `NetworkManager`, `wpa_supplicant`, `thermald`, `power-profiles-daemon`, `upower`, `systemd-oomd`, `ufw`, `apparmor`, `unattended-upgrades`, `fstrim.timer`, `chrony`, `snapd` | **Keep untouched** |
| **B. Useful User** | `PipeWire`/`WirePlumber`, `gnome-shell`, `Blur my Shell` (static `+2.2 MiB`), `ubuntu-dock`, `tiling-assistant`, `ubuntu-appindicators`, `wsdd` (LAN SMB discovery), `localsearch-3` (GNOME Search) | **Keep untouched** |
| **C. Optional** | `cups`/`cups-browsed` (printing), `avahi-daemon` (mDNS), `NetworkManager-wait-online.service` (`5.8s` boot wait in Phase 01 — measure fresh boot first!) | Evaluate in Phase 17B *only after host boot log* |
| **D. Potentially Unnecessary** | `kdump-tools` (`512 MB` `crashkernel` + `783 ms` boot in Phase 01), `ModemManager` (no WWAN modem) | Evaluate in Phase 17B *only with explicit user approval* |
| **E. Unknown / Host-Verify** | Live `systemd-analyze blame` post-Phase 15, `user` autostart entries, live `journalctl` errors | Run `17-performance-audit.sh` on host |

---

## 3. Scripts Created & Exact Host Commands

```bash
# 1. Full read-only host audit (PSS app grouping, boot, services, GNOME, GPU) -> logs/
/home/mahdi/Ubuntu-Setup/scripts/17-performance-audit.sh

# 2. Dedicated battery & storage audits (read-only) -> logs/
/home/mahdi/Ubuntu-Setup/scripts/17-battery-audit.sh
/home/mahdi/Ubuntu-Setup/scripts/17-storage-audit.sh

# 3. Real-world timed benchmarks (NO synthetic stress!)
#    a) Idle: close heavy work windows, leave desktop resting for 60s
/home/mahdi/Ubuntu-Setup/scripts/17-performance-monitor.sh --idle

#    b) Workload: use normal AI/dev/browser multitasking for 60s
/home/mahdi/Ubuntu-Setup/scripts/17-performance-monitor.sh --workload

#    c) Battery: unplug AC first, use normal brightness/workflow for 120s
/home/mahdi/Ubuntu-Setup/scripts/17-performance-monitor.sh --battery

# 4. Optional privileged read-only checks (SMART + Timeshift size)
sudo smartctl -H -A /dev/sda
sudo du -sh /timeshift/snapshots/*
```

*Stopped cleanly before Phase 17B — paste the real host log summaries so optimizations are driven purely by measured host data.*
