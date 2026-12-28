# Desktop Design & Transformation Plan — HellsKitchen OS *(FINAL)*

> **CONFIRMED DESIGN:** **HYBRID — GRAPHITE FOCUS + BLUE GLASS**  
> **Effective Date:** 2026-12-26  
> **Platform:** Ubuntu `26.04.1 LTS` (`resolute`) · **GNOME Shell `50.1`** · **Wayland** · **Intel UHD Comet Lake GT2** · **Dual `1920×1080 @ 60 Hz`**  
> **Audio Notice:** Existing working audio configuration is strictly **preserved untouched**.

---

## 1. Locked Visual Specification

### A. Color Tokens
| Role | Hex | Notes |
| :--- | :--- | :--- |
| Primary background | `#111113` | Deep graphite backdrop & panel foundation |
| Application background | `#1C1C1E` | Opaque app, IDE, and terminal surfaces |
| Secondary surface | `#2C2C2E` | Sidebars, popovers, inputs, elevated cards |
| Accent color | `#64A8FF` | Focus ring, active states, minimal dock dot |
| Primary text | `#F5F5F7` | Crisp high-contrast UI & code text |
| Secondary text | `#A1A1AA` | Metadata, hints, subdued labels |

### B. Surface & Layout Blueprint
```text
┌──────────────────────────────────────────────────────────────────────┐
│ Activities                Sat 26 Dec 22:10            [EN] 📶 🔋 ⏻  │  ← Minimal dark glass top bar
├──────────────────────────────────────────────────────────────────────┤
│  ● ● ●  Application Title (#1C1C1E opaque surface, minimal shadow)   │
│                                                                      │
│                   Clean Dark Graphite Abstract Wallpaper             │
│                       (Static — zero icons, zero widgets)            │
│                                                                      │
│               ┌─────────────────────────────────────┐                │
│               │  [Files] [Browser] [Ptyxis] [IDE]   │                │  ← Blue-tinted glass pill dock
│               └─────────────────────────────────────┘                │     (bottom center, ~40px, intellihide)
└──────────────────────────────────────────────────────────────────────┘
```

| Area | Specification | Implementation Strategy |
| :--- | :--- | :--- |
| **Desktop** | Dark graphite abstract static wallpaper, no desktop icons, no widgets | Disable `ding@rastersoft.com`; set static wallpaper in `wallpapers/` |
| **Dock** | Bottom-centered floating rounded pill, subtle blue-tinted glass, intelligent auto-hide, **~40 px icons**, minimal indicators | Reuse existing **`ubuntu-dock@ubuntu.com`** (`dash-max-icon-size=40`, `extend-height=false`, `dock-fixed=false`, `running-indicator-style='DOTS'`, `custom-background-color=true`, `#1c2434` + `0.68` opacity) |
| **Top Panel** | Minimal transparent dark glass, centered clock, essential indicators only | Native GNOME top bar + optional minimal CSS via user theme (`~/.themes/`) or `Blur my Shell` (panel-only) |
| **Windows** | Graphite dark surfaces, **left-side macOS-style controls**, subtle rounded corners, **opaque coding & terminal**, minimal shadows | Native `button-layout='close,minimize,maximize:'`, GTK4/Libadwaita native rounding, `Ptyxis` `#1C1C1E` `100%` opaque |
| **Typography** | `Inter` (UI) · `JetBrains Mono` (code/terminal) · `Noto Sans Bengali` (fallback) | APT `fonts-inter` + `fonts-jetbrains-mono` + existing `fonts-noto-core` |
| **Blur Budget** | **Dock and top panel ONLY** | Zero blur on app windows, terminal, popovers, or background daemons |
| **Motion** | Lightweight, responsive, native Wayland | Keep `enable-animations=true`; native 3-finger touchpad gestures & Overview |

---

## 2. Verified Backup & Recovery Readiness

| Layer | Location / State | Verified Status |
| :--- | :--- | :--- |
| **User-Session Backup** | `backups/user-session-20261226-220719/` | ✅ **VERIFIED (`17 / 17` SHA-256 OK)** — includes all 13 targeted `dconf` dumps, `monitors.xml`, `gnome-extensions-enabled.txt`, `snap-list.txt` |
| **Baseline System Manifests** | `backups/baseline-20261226-213620/` | ✅ **VERIFIED (`14 / 14` SHA-256 OK)** — APT manual/dpkg manifests, sources, `ufw.conf`, `20auto-upgrades`, `alsa-base.conf` |
| **Timeshift Binary** | `timeshift 25.12.4-1` | ✅ **Installed** |
| **Timeshift Snapshot** | `/timeshift/snapshots/` (`HellsKitchen-Clean-Baseline`) | ⚠️ **Unverified from sandbox** (`/timeshift` not mounted in sandbox — confirm `sudo timeshift --list` before desktop changes) |
| **Intel VA-API Stack** | `intel-media-va-driver-non-free`, `vainfo`, `mesa-utils`, `vulkan-tools` | ✅ **Installed** *(runtime outputs unverified from sandbox)* |

**Baseline User Defaults Confirmed From Backup:**
- `color-scheme='prefer-dark'`, `gtk-theme='Yaru-dark'`, `icon-theme='Yaru-dark'`
- `ubuntu-dock`: `BOTTOM`, `extend-height=false`, `dock-fixed=false`, `dash-max-icon-size=38`
- Enabled extensions (7 bundled): `ding@rastersoft.com`, `snapd-prompting@canonical.com`, `snapd-search-provider@canonical.com`, `tiling-assistant@ubuntu.com`, `ubuntu-appindicators@ubuntu.com`, `ubuntu-dock@ubuntu.com`, `web-search-provider@ubuntu.com`

---

## 3. Minimum Required Packages, Extensions & Theme Assets

### A. Essential (Minimum Required for Core Design)
| Item | Source | Version (`resolute`) | Purpose |
| :--- | :--- | :--- | :--- |
| `fonts-inter` | Official APT | `4.1+ds-1` | Desktop UI font (`Inter`) |
| `fonts-jetbrains-mono` | Official APT | `2.304+ds-6` | Coding & terminal font (`JetBrains Mono`) |
| `gnome-tweaks` | Official APT | `49.0-1` | Clean font/icon/cursor/window tuning |
| Static dark graphite wallpaper | Local `wallpapers/` | `1920×1080` PNG/JPG | Zero CPU/GPU cost, clean `#111113` canvas |
| Existing `ubuntu-dock@ubuntu.com` | Built-in | Bundled (GNOME 50) | Floating pill dock (reused!) |
| Existing `tiling-assistant@ubuntu.com` | Built-in | Bundled (GNOME 50) | Native window snapping/tiling (reused!) |
| Existing `ubuntu-appindicators@ubuntu.com` | Built-in | Bundled (GNOME 50) | Essential tray icons (reused!) |
| Existing `Noto Sans Bengali` | Built-in (`fonts-noto-core`) | Installed | Bangla fallback (reused!) |

### B. Optional (Add ONLY After Verifying GNOME 50 Compatibility & Clear Value)
| Item | Source | Version / Gate | Purpose |
| :--- | :--- | :--- | :--- |
| `papirus-icon-theme` | Official APT | `20250501+git20260316-0ubuntu1` | Consistent minimal dark icons |
| `bibata-cursor-theme` | Official APT | `2.0.6-1build1` | Crisp minimal cursor at `1080p` |
| `gnome-shell-extension-user-theme` | Official APT | **`50.0-1`** (GNOME 50 verified!) | User-level Shell CSS (`~/.themes/` — **zero system theme edits!**) |
| `gnome-shell-extension-manager` | Official APT | `0.6.5-1` | Inspect & manage GNOME 50 extensions |
| `Blur my Shell` | `extensions.gnome.org` | **MUST verify Shell 50 support first** | Subtle blur strictly on **dock + top panel only** (disable app/overview/lock blur if redundant) |
| `Clipboard Indicator` | `extensions.gnome.org` | **MUST verify Shell 50 support first** | Lightweight clipboard history for coding & AI prompts |
| `JetBrainsMono Nerd Font` | `~/.local/share/fonts` | Manual (Phase 06 terminal) | Prompt icons for `Starship` in `Ptyxis` |

**Explicitly Excluded:** `Dash to Panel`, `Plank`, duplicate tilers, `Conky`/monitoring widgets, live wallpapers, system-wide `/usr/share/themes` edits, `tlp`, audio tools.

---

## 4. Detailed Desktop Transformation Checklist *(Do NOT Execute Yet)*

### Gate 0 — Pre-Flight Confirmation
- [x] Verify `backups/user-session-20261226-220719/` (`17/17` SHA-256 OK)
- [ ] Confirm `sudo timeshift --list` shows `HellsKitchen-Clean-Baseline` on host
- [ ] Capture quick baseline metrics (`free -h`, `gnome-shell` RSS, idle temp)

### Stage 1 — Essential Native Configuration *(Zero Third-Party Extensions)*
- [ ] Install essential APT packages: `fonts-inter`, `fonts-jetbrains-mono`, `gnome-tweaks` *(zero removals check via `apt-get -s` first)*
- [ ] Set UI fonts via `gsettings`:
  - `font-name='Inter 10.5'` (or `10` — tune visually)
  - `document-font-name='Inter 10.5'`
  - `monospace-font-name='JetBrains Mono 11'`
- [ ] Move window controls left: `org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'`
- [ ] Disable desktop icons cleanly: `gnome-extensions disable ding@rastersoft.com`
- [ ] Show clean battery % in top bar: `org.gnome.desktop.interface show-battery-percentage true`
- [ ] Configure `ubuntu-dock` (native `gsettings` only):
  - `dock-position='BOTTOM'`, `extend-height=false`, `dock-fixed=false`, `autohide=true`
  - `dash-max-icon-size=40`, `running-indicator-style='DOTS'`
  - `show-mounts=false`, `show-trash=false` (optional)
  - Blue-tinted glass pill color (`custom-background-color=true`, `background-color='#1c2434'`, `background-opacity=0.68`, `transparency-mode='FIXED'`)
- [ ] Place static dark graphite abstract wallpaper (`#111113` tones) in `wallpapers/` and apply via `gsettings`
- [ ] Configure `Ptyxis` terminal palette to **opaque `#1C1C1E`**, `#F5F5F7` text, `#64A8FF` accent, `JetBrains Mono 11`

### Stage 2 — Optional Polish *(Reversible User-Level Only)*
- [ ] Install optional `papirus-icon-theme` + `bibata-cursor-theme` (apply via `gsettings` / `gnome-tweaks`)
- [ ] Install `gnome-shell-extension-user-theme` (`50.0-1`) + custom **user-level** `~/.themes/HellsKitchen-Graphite/gnome-shell/gnome-shell.css` for refined rounded dock pill (`#1c2434` subtle blue tint + `#64A8FF` running dot) and minimal `#111113` translucent top bar
- [ ] Verify GNOME Shell 50 compatibility on `extensions.gnome.org` **before** installing `Blur my Shell` → enable **ONLY** `panel` and `dash-to-dock` blur (turn **OFF** applications, overview, lockscreen, screenshot, coverflow blur!)
- [ ] Optional: add `Clipboard Indicator` *(only if Shell 50 supported)*

### Stage 3 — Dual-1080p Verification & Rollback Test
- [ ] Confirm smooth animations & dragging across `eDP-1` and `HDMI-A-2`
- [ ] Confirm coding/terminal windows are **100% opaque `#1C1C1E`** with crisp text
- [ ] Check `journalctl --user -b | grep -iE 'error|extension|gnome-shell'` (zero extension JS errors)
- [ ] Compare `gnome-shell` RAM & idle temps against Gate 0 baseline
- [ ] Test lock/unlock and suspend/resume (verify dock/top-bar blur survives cleanly)
- [ ] Capture new `dconf` snapshot (`backups/user-session-post-design/`)

### Fast Rollback (Any Stage)
```bash
# Disable all user extensions immediately (works from TTY Ctrl+Alt+F3 too)
gsettings set org.gnome.shell disable-user-extensions true

# Restore verified pre-design user-session backup
cd /home/mahdi/Ubuntu-Setup/backups/user-session-20261226-220719/dconf
dconf load /org/gnome/desktop/interface/ < desktop-interface.ini
dconf load /org/gnome/desktop/wm/preferences/ < wm-preferences.ini
dconf load /org/gnome/desktop/background/ < desktop-background.ini
dconf load /org/gnome/shell/extensions/dash-to-dock/ < ubuntu-dock.ini
dconf load /org/gnome/Ptyxis/ < ptyxis-terminal.ini
gnome-extensions enable ding@rastersoft.com
```
