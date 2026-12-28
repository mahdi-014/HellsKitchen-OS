# Performance Baseline Record — HellsKitchen OS

## Historical vs Current Comparable Metrics

| Metric | Phase 01 (`2026-12-26 18:37–21:26`) | Phase 09 Pre-Blur (`22:41`) | Phase 09 Post-Blur (`22:47`) | Phase 17A Sandbox (`2026-12-27 01:58`) |
| :--- | :--- | :--- | :--- | :--- |
| **`MemAvailable`** | `9.2 GiB` | `9.9 GiB` | — | **`9.3 GiB`** (`14.8 GiB` total) |
| **`AnonPages` / `Cached`** | `3.3 GiB` / `4.8 GiB` | — | — | `3.3 GiB` / `8.5 GiB` |
| **`SwapUsed` (`/swap.img`)** | `0 B` | `24 KiB` | — | **`152 KiB`** / `4.0 GiB` |
| **PSI Memory (`some`/`full`)** | — | — | — | **`0.00` / `0.00`** |
| **`gnome-shell` RSS** | — | **`359,276 KB`** (`350.9 MiB`) | **`361,528 KB`** (`353.1 MiB`) | Host check pending |
| **CPU Package Temp** | `55°C` | `47°C` | — | `63°C` (light load) |
| **Battery Health** | `70.02%` (`2,223 mAh`) | — | — | `70.08%` (`2,225 mAh`) |
| **Root SSD Used (`/dev/sda2`)** | `13G` (`3%`) | — | — | `33G` (`8%`, `411G` free) |
| **Cold Boot Time** | `22.367s` | — | — | Host re-measure pending |

**Static Blur Cost Verified:** `+2,252 KB` (`+2.2 MiB`) RSS overhead — negligible!

## Benchmark Logs Directory
All timestamped logs are saved inside `/home/mahdi/Ubuntu-Setup/logs/`:
- `phase09-perf-baseline-20261226-224124.txt` (pre-blur host)
- `phase17a-battery-20261227-015817.log` (sandbox)
- `phase17a-storage-20261227-015818.log` (sandbox)
- `phase17a-audit-*.log` *(generated on host)*
- `phase17a-{idle,workload,battery}-*.log` *(generated on host)*
