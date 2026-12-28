# Optimization Recommendations — HellsKitchen OS *(Evidence-Based)*

> **No optimizations applied yet.** Ranked strictly from measured data — avoiding generic Linux tweaks, speculative changes, or chasing "low RAM" when `MemAvailable = 9.3 GiB` and PSI = `0.00`.

---

## P0 — Critical Problems
**None found.** `oom_kill=0`, PSI memory `0.00`, `0` failed services, SSD `8%` used (`411G` free), `taint=0`, UFW active (`PASS=6/0/0`).

## P1 — High-Value Optimizations *(Evaluate After Host Logs)*

### 1. Disable `NetworkManager-wait-online.service` *(If Boot Log Confirms Stall)*
- **Measured Condition:** `5.846s` in Phase 01 boot blame.
- **Problem:** Delays graphical target slightly waiting for full online check when no boot-time network mount exists.
- **Solution:** Confirm current `systemd-analyze blame` first; then optionally disable/mask.
- **Risk / Reversibility:** Low; `sudo systemctl unmask --now NetworkManager-wait-online.service`.

### 2. Optional `kdump-tools` / `crashkernel` Review *(+512 MB RAM, ~0.8s Boot)*
- **Measured Condition:** `/proc/cmdline` reserves `512 MB` RAM for crash dumps (`kdump-tools.service` `783 ms`).
- **Solution:** Only if desired — personal laptops rarely need kernel crash-dump core files.
- **Risk / Reversibility:** Low; restore `/etc/default/grub` backup + `sudo update-grub`.

### 3. On-Demand App Discipline (AI Multitasking Workflow)
- **Measured Condition:** Battery health is **`70.08%`** (`~25.4 Wh`). Electron/Chromium AI apps (Brave, ChatGPT, Antigravity App, Antigravity IDE, Obsidian, ONLYOFFICE, Telegram) add up if all stay open simultaneously on battery.
- **Solution:** Keep zero unnecessary autostart entries; enable **Brave Memory Saver** (`brave://settings/system`) and switch to `power-saver` profile when unplugged.
- **Risk / Reversibility:** Zero risk; instant toggle.

## P2 — Optional Improvements
- **Disable `ModemManager` / `cups-browsed`** *(only if you never use cellular modems or network printers)* — tiny RAM/boot gain; verify with `systemd-analyze` first.
- **Test `eDP-1` `40 Hz` mode on battery** — internal `CMN` panel advertises native `40.00 Hz` EDID mode (measure actual wattage delta with `17-performance-monitor.sh --battery` first!).
- **Inspect `vm.swappiness` only if swap usage rises** — currently `152 KiB` used (zero benefit changing today).

## P3 — Negligible Benefit / Skip
- **ZRAM:** **Skip today.** `9.3 GiB` free/available, `152 KiB` swap used, PSI memory `0.00`. Revisit only if heavy future Docker/Android/ML workloads push swap pressure up.
- **TLP / `auto-cpufreq`:** **Skip.** Conflicts with native `power-profiles-daemon` (`0.30-2`) + `thermald` (`2.5.11`), which work cleanly out of the box.
- **Disabling Blur My Shell / Animations:** **Skip.** Measured static blur cost is only **`+2.2 MiB`** RSS — keep the premium desktop!
- **Clearing Linux Page Cache / Reducing `Cached`:** **Skip.** `8.5 GiB` page cache is *free, useful* disk speedup automatically reclaimed on demand.
- **Switching SATA SSD I/O scheduler away from `mq-deadline`:** **Skip.** `mq-deadline` is appropriate for SATA AHCI SSDs.
- **Disabling CPU security mitigations:** **Prohibited.**
