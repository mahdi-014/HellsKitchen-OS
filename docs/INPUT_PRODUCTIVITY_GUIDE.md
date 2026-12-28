# Input & Touchpad Productivity Guide — Phase 19D

**Environment:** Walton Tamarind EX7 Pro · Ubuntu `26.04.1 LTS` · GNOME Shell `50.1` · Wayland  
**Detected External Mice:** `A4Tech USB Mouse` (`09da:c10a`), `COMPANY 2.4G Device Mouse` (`09da:2403`) — **completely untouched!**

---

## 1. Before / After Settings Table (`org.gnome.desktop.peripherals.touchpad`)

| Key | Schema Default | Phase 19D Target | Why |
| :--- | :---: | :---: | :--- |
| `tap-to-click` | `true` | `true` | Effortless single-finger click |
| `tap-and-drag` | `true` | `true` | Smooth drag-and-drop & selection |
| `two-finger-scrolling-enabled` | `true` | `true` | Smooth modern scrolling |
| `edge-scrolling-enabled` | `false` | `false` | Avoids accidental right-edge scroll jumps |
| `disable-while-typing` | `true` | `true` | Essential palm protection (no pressure axis on FTCS1000) |
| **`click-method`** | `'default'` | **`'fingers'`** | **True macOS-style 2-finger right-click anywhere on clickpad** |
| **`accel-profile`** | `'default'` | **`'adaptive'`** | Comfortable precision across slow & fast flicks |
| `send-events` | `'enabled'` | `'enabled'` | Never disables touchpad alongside external mouse |
| `natural-scroll` | `true` | **Unchanged** *(opt. flag)* | User preference — never silently reversed |
| `speed` | `0.0` | **Unchanged** *(opt. flag)* | Adjust only with `--speed -1.0..1.0` if desired |
| `tap-and-drag-lock` | `false` | **Unchanged** *(opt. flag)* | Optional via `--drag-lock` / `--no-drag-lock` |

### External Mouse (`org.gnome.desktop.peripherals.mouse`) — UNTOUCHED
- `natural-scroll = false` (traditional wheel)
- `speed = 0.0`
- `accel-profile = 'default'`

---

## 2. Exact Host Commands (No `sudo`)

```bash
# 1. Read-only hardware & input audit
/home/mahdi/Ubuntu-Setup/scripts/19-input-audit.sh

# 2. Preview recommended touchpad settings
/home/mahdi/Ubuntu-Setup/scripts/19-input-configure.sh --dry-run

# 3. Apply recommended settings (preserves scroll direction & speed!)
/home/mahdi/Ubuntu-Setup/scripts/19-input-configure.sh --apply

# Optional independent choices (combine freely):
#   --natural-scroll       (macOS direction)
#   --traditional-scroll   (Windows direction)
#   --speed 0.25           (range -1.0 to 1.0)
#   --drag-lock            (hold drag briefly after lifting finger)

# 4. Verify live configuration & preserved invariants
/home/mahdi/Ubuntu-Setup/scripts/19-input-verify.sh

# 5. Rollback anytime
/home/mahdi/Ubuntu-Setup/scripts/19-input-rollback.sh --dry-run
/home/mahdi/Ubuntu-Setup/scripts/19-input-rollback.sh
```

---

## 3. Preserved Unchanged
Dock `minimize-or-previews`, smart placement, current-workspace tiling popup, blue focus indicator, native right-side window controls, Tiling Assistant, `Alt+Tab`/`Super+Tab`, `Super+Space` English/Bangla, display scaling, dual-monitor layout, audio/USB sound card, security/UFW, zero extra daemons or packages.

*Stopping cleanly before Phase 19E or Phase 20.*
