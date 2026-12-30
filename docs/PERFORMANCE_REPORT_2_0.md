# HellsKitchen OS 2.0 — Performance Report

> **Honesty Rule:** Every number below is a real measured output captured on this host. Post-migration values remain *pending* until live installation and testing are approved and executed.

---

## 1. Test Environment

- **Machine:** Intel Core `i7-10510U` (4C / 8T) · Intel UHD Comet Lake GT2 (`i915`)
- **OS / Compositor:** Ubuntu `26.04.1 LTS` · Kernel `7.0.0-56-generic` · GNOME Shell `50.1` · Mutter `50.1` (Wayland)
- **Displays:** `HDMI-2` `1920×1080 @ 100.003 Hz` (primary) + `eDP-1` `1920×1080 @ 60.008 Hz`
- **Memory / Swap:** `15,168 MiB` usable RAM · `4,095 MiB` `/swap.img` (`0 MiB` used; no ZRAM)
- **Active Kernel / Network / Power:** MGLRU `0x0007` · `iwlmvm power_scheme=1` · `power-profiles-daemon` (`balanced`)

---

## 2. Historical Reference vs. Fresh Phase A Baseline

| Metric | Historical Dec 28 Pure-Idle Report | **Fresh Phase A Active Baseline (`2026-12-30T11:23:57+06:00`)** | Notes |
| :--- | :--- | :--- | :--- |
| **Workload Context** | 120s untouched idle | Active dev session (Chrome, Brave, ChatGPT, Antigravity IDE, `agy` open; 10s sample) | Re-run at pure idle before comparing modes! |
| **System CPU Avg** | `0.30%` | **`19.98%`** | Includes active Electron/browser processes |
| **GNOME Shell CPU** | `0.05%` | **`7.40%`** *(of 1 core)* | Active compositing on `100 Hz` + `60 Hz` dual displays |
| **GNOME Shell RSS** | — | **`294.4 MiB`** | `pid 4152`, uptime `54+ min` |
| **RAM Used (`free -m`)** | — | **`7,711 MiB`** | Total `15,168 MiB` (includes shared `1,497 MiB` & apps) |
| **RAM Available (`free -m`)** | `11,570.2 MiB` | **`7,456 MiB`** | `buff/cache`: `7,045 MiB`, `free`: `2,240 MiB` |
| **Swap Used** | `0 MiB` | **`0 MiB`** | `/swap.img` (`4,095 MiB` total) |
| **CPU Package Temp** | `47°C → 36°C` | **`60.0°C`** | `acpitz`: `65.0°C`, `pch_cannonlake`: `51.0°C`, `iwlwifi_1`: `44.0°C` |
| **Battery Capacity** | `70.08%` (`25.365 Wh`) | **`73.76%`** (`26.699 Wh` / `36.195 Wh`) | `100%`, `fully-charged`, `0 W` rate (AC) |
| **Failed Units (sys / user)** | `0 / 0` | **`0 / 0`** | Clean |
| **`gnome-shell` `JS ERROR`s** | `0` | **`1`** *(pre-existing `ubuntu-dock` / `FolderIcon` disposed object)* | Recorded in `backups/v2-pre-migration-20261230-112129/meta/journal-gnome-shell-baseline.txt` |

---

## 3. Mode Comparison Matrix *(To Be Populated After Live Approval & Apply)*

Run with comparable idle/workload state after live installation:

```bash
./v2/scripts/benchmark.sh before-idle 60
hk-mode premium     && sleep 5 && ./v2/scripts/benchmark.sh premium-idle 60
hk-mode balanced    && sleep 5 && ./v2/scripts/benchmark.sh balanced-idle 60
hk-mode performance && sleep 5 && ./v2/scripts/benchmark.sh performance-idle 60
```

| Profile | System CPU Avg | GNOME Shell CPU | GNOME Shell RSS | RAM Used | RAM Available | `x86_pkg_temp` | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **BEFORE (active snapshot)** | `19.98%` | `7.40%` | `294.4 MiB` | `7,711 MiB` | `7,456 MiB` | `60.0°C` | Measured `2026-12-30` |
| **BEFORE (pure idle)** | *pending* | *pending* | *pending* | *pending* | *pending* | *pending* | Run after closing heavy apps |
| **PREMIUM** (`pipeline_liquid_glass`) | *pending* | *pending* | *pending* | *pending* | *pending* | *pending* | Evaluate `100 Hz` refraction GPU cost |
| **BALANCED** *(default static)* | *pending* | *pending* | *pending* | *pending* | *pending* | *pending* | Daily-use target |
| **PERFORMANCE** *(blur & anim off)* | *pending* | *pending* | *pending* | *pending* | *pending* | *pending* | Gaming & heavy workloads |

---

## 4. Separate Future Optimization Evaluation (Deferred)

- **ZRAM (`systemd-zram-generator`):** Deferred during UI migration so baseline/after UI numbers stay isolated. Current swap usage is `0 MiB`, with `7.46 GiB` RAM available even under heavy multi-browser + IDE load. Re-evaluate only if real memory pressure appears under gaming/heavy workloads.
- **GPU Utilization / Power (`intel_gpu_top`):** Not currently installed; optional read-only measurement tool if you want direct Intel UHD GT2 engine % readings across the 3 profiles.
