# Performance & Efficiency Plan — HellsKitchen OS *(Updated)*

> **Hardware Target:** `i7-10510U` (4C/8T) · Intel UHD GT2 (`i915`) · `14.81 GiB` usable RAM · `WALTON WS151` SATA SSD (`ext4`) · Dual `1920×1080 @ 60 Hz` · Battery **`70.02%` (`25.34 Wh`)** · Ubuntu `26.04.1` / GNOME `50.1` / Wayland.  
> **Rule:** **Measure before and after every change. Zero speculative tweaks.**

---

## 1. Confirmed High-Value Improvements (Evidence-Based)

| Optimization | Baseline Evidence | Action | Measurement Metric |
| :--- | :--- | :--- | :--- |
| **Intel VA-API Quick Sync** | `intel-media-va-driver-non-free` **not installed** | Install `intel-media-va-driver-non-free` + `vainfo` (after snapshot!) | `vainfo` shows `iHD` + H.264/HEVC/VP9; lower CPU% on 1080p YouTube |
| **Light Glass Budget** | Comet Lake GT2 + dual 1080p60 | Keep blur to top bar/dock/overview only; `100%` opaque app windows; no live wallpaper | `gnome-shell` RAM, frame smoothness, idle wattage |
| **Lightweight Shell** | Fresh install | Pure `zsh` + `starship` (no heavy plugin frameworks) | `time zsh -i -c exit` target `< 100 ms` |
| **Cloud AI Offloading** | 15W U-series CPU, no dGPU | Use Antigravity + cloud AI; **no Ollama/local LLMs** | Saves GBs of RAM/SSD & preserves battery |
| **Extension Minimalism** | 7 system extensions, 0 third-party | Reuse `ubuntu-dock` & `tiling-assistant`; add only GNOME 50-verified essentials | Zero JS errors in `journalctl --user` |
| **On-Demand Dev Services** | `14.81 GiB` RAM | Avoid always-on Docker/PostgreSQL/MySQL boot daemons; run per-project | Free RAM & faster startup |
| **Battery Discipline** | `70.02%` health (`25.34 Wh`) | Keep **`power-profiles-daemon`** (`power-saver` unplugged, `balanced` default); optional `eDP-1` `40 Hz` test on battery | Discharge rate (`W`) via `upower` |
| **SSD Maintenance** | `fstrim.timer` **already enabled**, 3% used | Keep default `mq-deadline` + weekly TRIM | Zero action needed |

---

## 2. Baseline Metrics to Measure Against (Phase 01)

- **Total Cold Boot:** `22.367s` (`3.381s` firmware + `4.589s` loader + `1.064s` kernel + `1.960s` initrd + `11.371s` userspace)
- **Slowest Boot Units:** `plymouth-quit-wait.service` (`7.185s`), `NetworkManager-wait-online.service` (`5.846s`), `kdump-tools.service` (`783ms`)
- **RAM Baseline (desktop + browser + IDE):** `5.6 GiB` used / `9.2 GiB` available / `14.81 GiB` total
- **Idle Temperatures:** CPU `55°C`, PCH `40°C`, ACPI `46°C`, Wi-Fi `33°C` (`thermald` active)
- **Swap:** `4.0 GiB` `/swap.img` (`0 B` used, `vm.swappiness=60`)

---

## 3. Explicitly Deferred / Prohibited Tweaks

- ❌ **Do NOT install `tlp`** (conflicts with `power-profiles-daemon`).
- ❌ **Do NOT disable `crashkernel` or system services automatically** (evaluate only later if measurably beneficial and explicitly approved).
- ❌ **Do NOT apply random kernel parameters, GRUB edits, or `sysctl` changes** before measuring real bottlenecks.
- ❌ **Do NOT modify audio parameters or USB autosuspend** (audio works; USB mouse/sound card must stay rock-solid).
- ❌ **Do NOT run `apt autoremove` automatically** or aggressively debloat Ubuntu desktop packages.
- ❌ **Do NOT add always-on monitoring widgets/Conky** — use `btop` on demand.
