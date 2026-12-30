# HellsKitchen OS 2.0 — Performance Report

> **Honesty Rule:** Every number below is a real measured output captured on this host. Confounded samples are explicitly labeled rather than smoothed or fabricated.

---

## 1. Test Environment

- **Machine:** Intel Core `i7-10510U` (4C / 8T) · Intel UHD Comet Lake GT2 (`i915`)
- **OS / Compositor:** Ubuntu `26.04.1 LTS` · Kernel `7.0.0-56-generic` · GNOME Shell `50.1` · Mutter `50.1` (Wayland)
- **Displays:** `HDMI-2` `1920×1080 @ 100.003 Hz` (`scale=1.0`, primary) + `eDP-1` `1920×1080 @ 60.008 Hz` (`scale=1.25`)
- **Memory / Swap:** `15,168 MiB` usable RAM · `4,095 MiB` `/swap.img` (`0 MiB` used; no ZRAM)
- **Active Kernel / Network / Power:** MGLRU `0x0007` · `iwlmvm power_scheme=1` · `power-profiles-daemon` (`balanced`, untouched by `hk-mode`)

---

## 2. Measured Before vs. After (Controlled Sessions)

| Scenario | Raw Log | Sample | System CPU Avg | `gnome-shell` CPU *(1 core)* | `gnome-shell` RSS | RAM Used | RAM Available | `x86_pkg_temp` | Notes |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Historical Dec 28 pure-idle** | `HELLSKITCHEN_COMPLETE_REPORT.md` | 120s | `0.30%` | `0.05%` | — | — | `11,570.2 MiB` | `47 → 36°C` | Reference only (no Antigravity/ChatGPT) |
| **BEFORE (active snapshot)** | — | 10s | `19.98%` | `7.40%` | `294.4 MiB` | `7,711 MiB` | `7,456 MiB` | `60.0°C` | Chrome, Brave, ChatGPT & Antigravity open |
| **BEFORE (controlled-idle)** | `logs/v2-bench-before-120s.txt` | 120s | **`4.51%`** | **`7.32%`** | **`297.8 MiB`** | `4,454 MiB` | `10,713 MiB` | `40.0°C` | `ChatGPT` + `Antigravity`/`agy` open |
| **AFTER — BALANCED** *(default)* | `logs/v2-bench-modes-compare.txt` | 45s | **`7.57%`** | **`10.49%`** | **`373.9 MiB`** | `2,971 MiB` | **`12,196 MiB`** | `43.0°C` | `Antigravity`/`agy` open; `ChatGPT` closed |
| **AFTER — PREMIUM** | `logs/v2-bench-modes-compare.txt` | 45s | **`4.08%`** | **`6.56%`** | **`375.2 MiB`** | `2,926 MiB` | **`12,241 MiB`** | `43.0°C` | Same session; settled lower CPU during window |
| **AFTER — PERFORMANCE** | `logs/v2-bench-modes-compare.txt` | 45s | `14.31%`* | `12.56%`* | **`376.4 MiB`** | `4,450 MiB`* | `10,717 MiB`* | `44.0°C` | \*Confounded: RAM jumped `+1.5 GiB` mid-window (desktop/app activity); re-run untouched for pure Performance baseline |

---

## 3. Key Findings

- **GNOME Shell RSS delta across modes:** `373.9 MiB` (**Balanced**) vs `375.2 MiB` (**Premium**) vs `376.4 MiB` (**Performance**) — only **`~2.5 MiB` spread** between all three profiles.
- **GNOME Shell RSS vs pre-migration:** `+~76 MiB` (`297.8 MiB` → `373.9 MiB`), driven primarily by the newly loaded `user-theme` stylesheet + `3840×2160` wallpaper textures (while total available RAM stayed at **`12.2 GiB`** with `0 MiB` swap used!).
- **CPU / Thermal stability:** Both **Balanced** and **Premium** hovered cleanly at **`43.0°C`** CPU package (`35–37°C` PCH, `41°C` Wi-Fi) with **`0` failed units** and **`0` new `gnome-shell` `JS ERROR`s**.
- **Battery:** `100%`, `fully-charged`, `0 W` discharge (AC), `73.76%` capacity (unchanged).
- **Standalone pure-idle command (close Antigravity first for apples-to-apples comparison vs Dec 28):**
  ```bash
  /home/mahdi/Ubuntu-Setup/v2/scripts/benchmark.sh pure-idle 120 | tee ~/Ubuntu-Setup/logs/v2-bench-pure-idle.txt
  ```

---

## 4. Deferred Optimizations (Not Applied During UI Migration)

- **ZRAM (`systemd-zram-generator`):** Still `0 MiB` swap used with `12.2 GiB` available RAM; no justification yet to alter existing swap/sysctl.
- **Qt packages (`qt5ct` / `qt6ct` / `Kvantum`) & Live wallpapers (`mpv`):** Deferred; existing `qt5/qt6-gtk-platformtheme` preserved.
