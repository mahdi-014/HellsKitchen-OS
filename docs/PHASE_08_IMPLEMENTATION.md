# Phase 08 Implementation — Native Desktop Transformation

**Design:** **HYBRID — GRAPHITE FOCUS + BLUE GLASS**  
**Date:** 2026-12-26 (+06:00)  
**Target:** Ubuntu `26.04.1 LTS` (`resolute`) · **GNOME Shell `50.1`** · **Wayland** · Dual `1920×1080 @ 60 Hz`

> [!IMPORTANT]
> **Honest Execution Boundary:** Because the execution sandbox does not expose your active GNOME D-Bus session or interactive `sudo`, **zero packages were installed and zero live desktop settings were changed from inside the sandbox.** Instead, three verified, idempotent, executable scripts were built, syntax-checked, and dry-run tested against Ubuntu 26.04's real GSettings schemas.

---

## 1. Recovery & Pre-Flight Status *(Verified / Recorded)*

| Layer | Status | Details |
| :--- | :--- | :--- |
| **Baseline Backup** | ✅ Verified | `backups/baseline-20261226-213620/` (`14/14` SHA-256 OK) |
| **User-Session Backup** | ✅ Verified | `backups/user-session-20261226-220719/` (`17/17` SHA-256 OK) |
| **Timeshift Snapshot** | ✅ User-Reported OK | `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`, `RSYNC`) |
| **Intel Graphics Stack** | ✅ Installed & User-Verified | `intel-media-va-driver-non-free`, `vainfo`, `mesa-utils`, `vulkan-tools` (`iHD`, OpenGL, Vulkan, H.264/HEVC/VP9 decode) |
| **Audio** | 🔒 Untouched | Zero audio troubleshooting or modifications |

---

## 2. Executable Scripts Created *(Completed & Dry-Run Verified)*

| Script | Purpose | Safety Features |
| :--- | :--- | :--- |
| [08-desktop-native.sh](file:///home/mahdi/Ubuntu-Setup/scripts/08-desktop-native.sh) | Applies Steps 1–7 (typography, left window buttons, desktop cleanup, floating blue-glass Ubuntu Dock, top panel, dark + blue accent) | Refuses `root`/`sudo`; checks `DBUS_SESSION_BUS_ADDRESS`; verifies `fonts-inter` & `fonts-jetbrains-mono`; validates every schema/key/writability; saves **UNSET vs EXPLICIT** original state in `backups/phase08-state-<TS>.tsv`; detects real `.desktop` IDs; idempotent; supports `--dry-run` |
| [08-desktop-rollback.sh](file:///home/mahdi/Ubuntu-Setup/scripts/08-desktop-rollback.sh) | Restores **only** modified keys back to exact prior `UNSET` (`gsettings reset`) or `EXPLICIT` (`gsettings set`) state + original `ding` enabled state | Refuses `root`/`sudo`; supports `--dry-run` |
| [08-desktop-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/08-desktop-verify.sh) | Verifies installed font packages, `fc-match` resolution, every live GSettings target (float-safe check for `0.68` opacity), `ding` disabled, `favorite-apps`, and `monitors.xml` preservation | Strictly read-only; prints `PASS`/`FAIL`/`WARN` summary |

**Dry-Run Verification Inside Sandbox:**
- `bash -n`: **0 syntax errors** on all 3 scripts.
- `./scripts/08-desktop-native.sh --dry-run`: **`0` unsupported/warned keys** across all 37 verified GNOME 50.1 keys.
- APT simulation (`apt-get -s install fonts-inter fonts-jetbrains-mono`): **`0 upgraded, 2 newly installed, 0 to remove, 0 not upgraded`** (official `resolute`).

---

## 3. Verified Target Packages & Desktop IDs

**Font Packages to Install (Pending Host `sudo`):**
- `fonts-inter` (`4.1+ds-1`, `Ubuntu:26.04/resolute`)
- `fonts-jetbrains-mono` (`2.304+ds-6`, `Ubuntu:26.04/resolute`)

**Verified Installed `.desktop` IDs for Dock Favorites:**
1. `org.gnome.Nautilus.desktop` *(Files)*
2. `firefox_firefox.desktop` *(Firefox Snap)*
3. `antigravity-app.desktop` *(Antigravity)*
4. `org.gnome.Ptyxis.desktop` *(Ptyxis Terminal)*
5. `org.gnome.Settings.desktop` *(Settings)*

---

## 4. Settings: Before (Schema/Backup Baseline) → After (Script Target)

| Area | Key | Before (Default/Baseline) | After |
| :--- | :--- | :--- | :--- |
| **Typography** | `interface.font-name` | `'Ubuntu Sans 11'` | `'Inter 11'` |
| **Typography** | `interface.document-font-name` | `'Sans 11'` | `'Inter 11'` |
| **Typography** | `interface.monospace-font-name` | `'Ubuntu Sans Mono 11'` | `'JetBrains Mono 11'` |
| **Typography** | `wm.preferences.titlebar-font` | `'Ubuntu Sans Bold 11'` | `'Inter Semi Bold 11'` |
| **Typography** | `text-scaling-factor` / `Noto Sans Bengali` | `1.0` / installed | *Preserved untouched* |
| **Windows** | `wm.preferences.button-layout` | `':minimize,maximize,close'` | `'close,minimize,maximize:'` |
| **Windows** | `mutter.dynamic-workspaces` / `enable-animations` | `true` / `true` | `true` / `true` |
| **Desktop** | `ding.show-home` / `show-drop-place` | `true` / `true` *(backup `show-home=false`)* | `false` / `false` |
| **Desktop** | `ding@rastersoft.com` extension | Enabled | **Disabled** *(files untouched!)* |
| **Dock** | `dock-position` / `extend-height` / `always-center-icons` | `'BOTTOM'` / `false` / `false` | `'BOTTOM'` / `false` / `true` |
| **Dock** | `dock-fixed` / `autohide` / `intellihide` | `false` / `true` / `true` | `false` / `true` / `true` |
| **Dock** | `dash-max-icon-size` / `custom-theme-shrink` | `38` / `true` | `40` / `true` |
| **Dock** | `transparency-mode` / `background-opacity` | `'DEFAULT'` / `0.80` | `'FIXED'` / `0.68` |
| **Dock** | `custom-background-color` / `background-color` | `false` / `'#ffffff'` | `true` / `'#1c2434'` *(blue-tinted glass)* |
| **Dock** | `running-indicator-style` / `dots-color` | `'DOTS'` / `'#ffffff'` | `'DOTS'` / `'#64a8ff'` *(Soft Blue)* |
| **Dock** | `show-mounts` / `show-trash` / `multi-monitor` | `true` / `true` / `false` | `false` / `false` / `false` |
| **Dock** | `favorite-apps` | Default Ubuntu list | `[Files, Firefox, Antigravity, Ptyxis, Settings]` |
| **Top Panel** | `show-battery-percentage` / `clock-show-weekday` | `false` / `false` | `true` / `true` |
| **Appearance** | `color-scheme` / `accent-color` | `'prefer-dark'` / `'orange'` | `'prefer-dark'` / `'blue'` |
| **Preserved** | Wallpaper, `monitors.xml`, GTK4/Libadwaita, audio | Current | *Preserved untouched* |

---

## 5. Exact Host Terminal Commands *(Pending Execution)*

Run these **in order** inside your normal Ubuntu GNOME terminal:

```bash
# 1. Install official Inter & JetBrains Mono fonts (interactive sudo, no -y)
sudo apt install fonts-inter fonts-jetbrains-mono

# 2. Optional preview (zero changes)
/home/mahdi/Ubuntu-Setup/scripts/08-desktop-native.sh --dry-run

# 3. Apply native Phase 08 desktop configuration (NO sudo!)
/home/mahdi/Ubuntu-Setup/scripts/08-desktop-native.sh

# 4. Verify installed fonts + every live GSettings value
/home/mahdi/Ubuntu-Setup/scripts/08-desktop-verify.sh
```

---

## 6. Features Requiring Next Visual-Assets / Extensions Phase *(Deferred)*

The following require user-level themes, assets, or GNOME 50-verified extensions — intentionally **NOT** implemented in this native stage:
- **True top-panel & dock Gaussian blur** → Requires `Blur my Shell` *(verify explicit GNOME 50 compatibility first; enable panel + dock only!)*
- **Custom rounded pill dock border & `#111113` translucent top panel CSS** → Requires `gnome-shell-extension-user-theme` (`50.0-1` in official `resolute` APT) + user-level `~/.themes/` CSS
- **Static dark graphite abstract wallpaper** (`#111113` tones) → Place in `wallpapers/` next phase
- **Minimal icon pack & cursor** (`papirus-icon-theme`, `bibata-cursor-theme`) → Next visual-assets phase
- **`#1C1C1E` exact opaque `Ptyxis` palette + `Zsh` + `Starship`** → Terminal phase
- **Exact `#64A8FF` accent color** → Native GNOME 50 offers `'blue'` enum (closest built-in); exact `#64A8FF` applies cleanly inside custom CSS/terminal/dock dot

---

## 7. Failed Operations & Rollback

- **Failed Operations:** None.
- **Instant Rollback:**
  ```bash
  # Restore exact pre-Phase-08 state (resets UNSET keys, restores EXPLICIT keys & ding)
  /home/mahdi/Ubuntu-Setup/scripts/08-desktop-rollback.sh
  ```
- **Emergency Fallback (even from TTY `Ctrl+Alt+F3`):**
  Restore directly from verified backup `backups/user-session-20261226-220719/dconf/` or Timeshift snapshot `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`).

---

## 8. Recommended Next Phase

After running Steps 1–4 above and confirming `./scripts/08-desktop-verify.sh` reports **`FAIL=0`**, proceed to **Phase 09 — Visual Assets & Subtle Glass Polish** (static dark graphite wallpaper, `papirus-icon-theme`, `bibata-cursor-theme`, GNOME 50-verified `user-theme` panel/dock CSS, and optional `Blur my Shell` restricted strictly to dock + top panel).
