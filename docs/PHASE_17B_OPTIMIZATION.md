# Phase 17B — Targeted Performance Optimization Report

**Date:** 2026-12-27 (+06:00)  
**Verdict:** ✅ **System is already healthy, cool, and well-tuned — NO risky system-level tweaks are justified.**  
**Original Phase 17A scripts & logs preserved untouched.** Zero packages installed, zero services disabled, zero kernel/GRUB/sysctl/desktop/audio/security edits made.

---

## 1. Verified Host Measurements *(User-Provided Logs in `logs/`)*

| Metric | Idle (`01:59:59`) | Workload (`02:01:10`) | Battery (`02:02:21`) |
| :--- | :--- | :--- | :--- |
| **CPU % (avg / peak / p95)** | `8.68%` / `15.31%` / `13.96%` | `9.60%` / `14.66%` / `13.92%` | `9.33%` / `18.22%` / `13.92%` |
| **CPU Freq (avg / peak)** | `731` / `950 MHz` | `910` / **`3,227 MHz`** | `719` / `1,318 MHz` |
| **Package Temp (avg / peak)** | `44.4°C` / `51°C` | `42.5°C` / `55°C` | `41.0°C` / `42°C` |
| **`MemAvailable`** | `9,546 MiB` | `9,589 MiB` | `9,678 MiB` |
| **Swap Used (`/swap.img`)** | `0.15 MiB` | `0.15 MiB` | `0.15 MiB` |
| **Power Draw (avg / peak)** | On AC (`0.00 W`) | On AC (`0.00 W`) | **`6.07 W` / `8.55 W`** (`p95 7.93 W`) |
| **GNOME Shell (`RSS`)** | `393.3 MiB` | `393.4 MiB` | `393.7 MiB` |

**Audit Snapshot (`01:59:50`):** Boot `22.367s` · `0` failed units · PSI mem/io `0.00` · OOM kills `0` · `411G` free · `fstrim.timer` active · Battery `70.08%` (`25.365 / 36.195 Wh`) · `powerprofilesctl = balanced` · `intel_pstate` active · Turbo ON · VA-API `iHD 26.1.2` verified · **`UFW ENABLED=yes`** preserved!  
**Application PSS:** Brave `1,599 MiB` (13 procs) · ChatGPT `1,445 MiB` (13 procs) · Antigravity App `698 MiB` (11 procs) · `language_server` `400 MiB` · GNOME Shell `292 MiB` (2 procs) · Codex `231 MiB`.

---

## 2. Benchmark Script Audit (`17-performance-monitor.sh`)

| Check | Finding | Impact on Your Numbers |
| :--- | :--- | :--- |
| **`/proc/stat` guest time** | `sum(vals)` includes `guest` + `guest_nice` (already inside `user` + `nice`!) | **Zero impact** (no VMs running — fixed in new scripts by summing `vals[:8]`!) |
| **Sampling drift** | `time.sleep(2)` + `ps -C gnome-shell` caused **59 samples** in 120s battery run | Negligible (~1.7% drift) |
| **`BAT_POWER_W = 0.00`** | On AC (`current_now=0`), prints `0.00 W` instead of `N/A (on AC)` | Clarified — battery run (`6.07 W`) is genuine |
| **`GNOME_SHELL_MB` label** | Actually **RSS** (`393 MiB`), NOT **PSS** (`292 MiB`) | Label clarified |
| **Missing `min` metric** | `stats()` skipped `min` (matters for `MemAvailable`) | Added in guidance; new script checks cleanly |
| **Why `idle` (`8.68%`) ≈ `workload` (`9.60%`)?** | **Real apps stayed open during "idle"!** (`MemAvailable` `9,546` vs `9,589 MiB`, `gnome-shell RSS` `393.29` vs `393.43 MiB`). `CPU_FREQ` reveals real workload bursts (`950` → **`3,227 MHz`**!). | Background Chromium/Electron timers (`ChatGPT` + `Brave`) drive baseline ~`7–8.5%` |

---

## 3. Boot Time Investigation — Keep Defaults!
- **`GRUB_TIMEOUT=0` (`hidden`)** — already zero delay!
- **`plymouth-quit-wait.service` (`7.185s`)** — normal GDM Wayland handoff for dual 1080p; **do NOT disable Plymouth**.
- **`NetworkManager-wait-online.service` (`5.846s`)** — **NOT** in the `graphical.target` critical chain; `/etc/fstab` has zero network mounts (`nfs`/`cifs`/`sshfs`/`_netdev`); wanted by background timers (`apt-daily`, `fwupd-refresh`, `cups-browsed`). Disabling it saves negligible desktop boot time. **Recommendation: keep default!**

---

## 4. What We Intentionally Preserved *(Zero Risky Tweaks)*
- **Memory/Swap:** `4 GB /swap.img`, `vm.swappiness=60`, `vm.vfs_cache_pressure=100`, dirty ratios, `systemd-oomd`, no ZRAM/Zswap.
- **Storage:** `mq-deadline`, `fstrim.timer`, no cache clearing, no Snap/Timeshift deletion.
- **Power/Thermal:** `power-profiles-daemon`, `thermald`, Turbo Boost ON, no `tlp`/`auto-cpufreq`/undervolt.
- **Desktop/Security:** Graphite Blue wallpaper, Blur my Shell (`+2.2 MiB`), Ubuntu Dock, animations, UFW active, AppArmor, CPU mitigations, audio/USB, Git/GitHub, Zsh/Ptyxis.

---

## 5. Evaluation of Only Worthwhile Optimizations *(All Zero-Risk, Manual)*
1. **Run `17-idle-diagnostics.sh` (120s)** — Pinpoints the exact background app behind the ~`8.7%` idle baseline using pure `/proc` interval deltas (zero `ps` forks!).
2. **Manual Brave Memory Saver & On-Demand AI Apps** — See [AI_APPLICATION_OPTIMIZATION.md](file:///home/mahdi/Ubuntu-Setup/docs/AI_APPLICATION_OPTIMIZATION.md).
3. **Power Saver on Battery** — See [BATTERY_OPTIMIZATION.md](file:///home/mahdi/Ubuntu-Setup/docs/BATTERY_OPTIMIZATION.md).

*(No apply/tweak script was created because **zero system-level edits are justified**.)*

---

## 6. Exact Host Terminal Commands *(Read-Only)*

```bash
# 1. 120s interval-based idle CPU breakdown (leave machine untouched!)
/home/mahdi/Ubuntu-Setup/scripts/17-idle-diagnostics.sh

# 2. Verify all defaults, power stack, UFW & security invariants remain intact
/home/mahdi/Ubuntu-Setup/scripts/17-performance-verify.sh
```
