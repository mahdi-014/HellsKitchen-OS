# Battery Optimization Guide — HellsKitchen OS

**Measured Host Baseline:**
- Battery health: **`70.08%`** (`25.365 Wh` full / `36.195 Wh` design)
- Unplugged dual-1080p power draw: **`6.07 W` average** (`8.55 W` peak, `p95 7.93 W`) — *already very strong for a dual-monitor i7-10510U workstation!*
- EC charging thresholds: **Unsupported** by Clevo/Walton firmware.

---

## Native, Zero-Risk Recommendations *(No TLP, No `auto-cpufreq`, No Undervolt)*

| Setting | Current State | Recommendation | Expected Benefit / Tradeoff | Risk & Rollback |
| :--- | :--- | :--- | :--- | :--- |
| **Power Profile (AC)** | `balanced` | **Keep `balanced`** | Responsive AI/coding bursts + Turbo intact | Zero |
| **Power Profile (Battery)** | `balanced` | **Toggle `power-saver` from Quick Settings when unplugged** | Lowers idle/boost wattage slightly; slightly softer peak bursts | Zero — toggle back anytime |
| **Low-Battery Auto Power Saver** | **`true`** *(verified)* | **Keep enabled** | Automatically switches at low battery | Zero |
| **Screen Dimming (`idle-dim`)** | **`true`** *(verified)* | **Keep enabled** | Saves backlight power when idle | Zero |
| **Sleep Inactive (AC / Battery)** | `'suspend'` / `'suspend'` *(verified)* | **Keep enabled** | Prevents accidental overnight drain | Zero |
| **Display Brightness** | ~28% baseline | Keep `25–40%` on battery | Largest single battery lever on 1080p laptop | Zero |
| **On-Demand App Discipline** | Zero autostart | Close heavy idle Electron tabs/apps on battery | Prevents background timers from keeping CPU awake | Zero |
| **Intel Turbo / `thermald`** | `no_turbo=0`, `thermald` active | **Preserve untouched** | Needed for responsive builds & thermal safety | Zero |

*(Exact watt savings are NOT fabricated — re-run `./scripts/17-performance-monitor.sh --battery` on `power-saver` anytime to measure your real difference!)*
