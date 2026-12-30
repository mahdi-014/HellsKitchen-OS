# HellsKitchen OS 2.0 — Liquid Glass Edition Migration Guide

**Branch:** `feat/hellskitchen-os-2.0` (from `main` @ `0350d5a`)  
**Target:** Ubuntu `26.04.1 LTS` · GNOME Shell `50.1` · Mutter `50.1` · Native Wayland  
**Hardware:** Intel `i7-10510U` · Intel UHD GT2 (`i915`) · `HDMI-2` (`1920×1080 @ 100 Hz`) + `eDP-1` (`1920×1080 @ 60 Hz`)  
**Design Reference:** [Spidermonkey1234/gleam-os](https://github.com/Spidermonkey1234/gleam-os) (MIT — design inspiration only; see [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md))

---

## 1. Architecture Summary

HellsKitchen OS 2.0 is a **user-level UI upgrade** on top of the existing Ubuntu GNOME 50.1 workstation — zero distribution replacement, zero compositor swap, zero root modifications to kernel/GRUB/APT/GDM3/network/audio/security.

```text
v2/
├── design-tokens/    # Single-source tokens (tokens.json, dark.css, light.css)
├── themes/           # HellsKitchen-Glass-Dark & HellsKitchen-Glass-Light (GNOME 50 User Themes)
├── icons/            # HellsKitchen-Icons-Dark & Light (18 original squircle SVGs, inherits WhiteSur)
├── gtk/              # Minimal opaque-interior GTK3 & GTK4/Libadwaita layers
├── qt/               # Policy note (keeps existing qt5/qt6-gtk-platformtheme)
├── wallpapers/       # Original 4K procedural Obsidian & Frosted Pearl PNGs + generator
├── profiles/         # premium.conf, balanced.conf (default), performance.conf
├── bin/              # Zero-daemon switchers: hk-mode, hk-theme
├── applications/     # Short-label .desktop launchers with custom icons
└── scripts/          # backup.sh, install.sh, rollback.sh, verify.sh, benchmark.sh, test-isolated.sh, patch-desktop-entries.py
```

---

## 2. Preserved vs. Modified Features

### Strictly Preserved (Untouched)
- Ubuntu `26.04.1 LTS`, Kernel `7.0.0-56-generic`, MGLRU (`0x0007`), `gdm3` login screen, Mutter `50.1` Wayland
- Intel `i915`, Mesa `26.2.4`, Vulkan `1.4`, VA-API `iHD 26.1.2`
- `HDMI-2` (`1920×1080 @ 100 Hz`) + `eDP-1` (`1920×1080 @ 60 Hz`)
- `tilingshell@ferrarodomenico.com` v18.0 layouts, gaps, and shortcuts (only preview-blur flags toggle in `hk-mode`)
- `hk-placement@local` & `~/.local/share/hk-desktop-v1/positions.json`
- `hk-display-switch.service` (automatic AC dual-monitor ↔ battery `eDP-1` switching)
- `ubuntu-dock@ubuntu.com`, all 12 pinned dock favorites, right-side `:minimize,maximize,close` window buttons
- `clipboard-history@manouchehr` (`Super+V`), `hk-flameshot` (`Print`), `ibus-avro` (`Super+Space`)
- All `Super+Shift+{A,I,C,G,H,L,O,T,W}`, `Super+Enter`, `Super+E`, `Super+B` shortcuts
- Brave PWAs (WhatsApp, Gemini, YouTube, Facebook), Chrome, Firefox, Antigravity IDE + AppArmor `userns`
- Steam Snap, `gaming-graphics-core26`, `gamemode 1.8.2`
- Wi-Fi `iwlmvm power_scheme=1`, PipeWire `1.6.2` + WirePlumber `0.5.13`, `power-profiles-daemon 0.30-2`, UFW, AppArmor
- Terminal (`Ptyxis`, `Zsh`, `Starship`), zero-clutter LaTeX, all v1 scripts & docs

### Added / Upgraded (User-Level Only)
- **GNOME Shell Themes:** `HellsKitchen-Glass-Dark` (*Obsidian Glass*) & `HellsKitchen-Glass-Light` (*Frosted Pearl*) importing upstream `resource:///org/gnome/shell/theme/gnome-shell-{dark,light}.css`
- **Desktop Surfaces:** Floating glass `#panel`, workspace indicator pills, refined `#dashtodockContainer` glass pill & `#64A8FF` dots, Quick Settings rounded glass cards/toggles/sliders, Notification Center & Calendar cards, Spotlight-style `.search-entry`, App Grid & `.app-folder-dialog`, OSDs, switchers, modal dialogs, and `.unlock-dialog` lock screen (`.login-dialog` / GDM3 untouched)
- **GTK3 & GTK4 / Libadwaita:** Managed import files (`~/.config/gtk-{3,4}.0/gtk.css` with `/* hellskitchen-v2-managed */` guard — refuses to overwrite unmanaged user CSS; coding/app interiors stay 100% solid)
- **Original 4K Wallpapers:** `hellskitchen-obsidian-glass-4k.png` & `hellskitchen-frosted-pearl-4k.png`
- **Utilities (0 MB idle):** `hk-theme [dark|light|toggle|status]`, `hk-mode [premium|balanced|performance|status|restore]`

---

## 3. Core Dependency (Requires User `sudo` Approval)

```bash
sudo apt install gnome-shell-extension-user-theme
```

- Official Ubuntu `resolute` repository (`50.0-1`, GNOME Shell 50 compatible).
- **Deferred:** `systemd-zram-generator`, `qt5ct`/`qt6ct`/`Kvantum`, live wallpapers (`mpv`), extra search extensions.

---

## 4. Safe Usage

```bash
# 1. Create verified pre-migration backup (already run for Phase A)
./v2/scripts/backup.sh

# 2. Preview installer changes (dry-run is the default)
./v2/scripts/install.sh --dry-run

# 3. Apply after installing gnome-shell-extension-user-theme & approving live changes
./v2/scripts/install.sh --apply --mode balanced --theme dark

#    Optional: skip lockscreen blur
./v2/scripts/install.sh --apply --no-lockscreen

#    Install a single component only
./v2/scripts/install.sh --apply --component themes

# 4. Switch themes & visual modes anytime (zero background daemons)
hk-theme toggle          # Obsidian Glass <-> Frosted Pearl
hk-mode balanced         # Recommended default (static glass)
hk-mode premium          # Full Liquid Glass refraction (check GPU/temp!)
hk-mode performance      # Gaming / heavy workloads (blur & animations off)
hk-mode restore          # Restore pre-mode values

# 5. Verify preserved features & schemas
./v2/scripts/verify.sh
```

---

## 5. Rollback & TTY Emergency Recovery

```bash
# Scoped rollback (removes only v2-managed files & restores v2 dconf keys)
bash ~/Ubuntu-Setup/v2/scripts/rollback.sh --scoped --dry-run
bash ~/Ubuntu-Setup/v2/scripts/rollback.sh --scoped

# Instant lockscreen-only revert (if lockscreen styling ever misbehaves)
bash ~/Ubuntu-Setup/v2/scripts/rollback.sh --lockscreen-only

# Full pre-migration backup recovery (SHA-256 verified)
bash ~/Ubuntu-Setup/v2/scripts/rollback.sh --full
```

If GNOME fails to load, press **`Ctrl+Alt+F3`**, log in, and run:

```bash
bash ~/Ubuntu-Setup/v2/scripts/rollback.sh --scoped
# Nuclear quick fallback (disables all user extensions temporarily):
dbus-run-session -- gsettings set org.gnome.shell disable-user-extensions true
```

---

## 6. Live Regression Test Checklist (Post-Apply)

- [ ] Nested preview (`gnome-shell --devkit`) check of Obsidian Glass & Frosted Pearl
- [ ] Login / logout cleanly
- [ ] Repeated lock (`Super+L`) & unlock + suspend/resume
- [ ] `HDMI-2` remains `1920×1080 @ 100 Hz`, `eDP-1` remains `1920×1080 @ 60 Hz`
- [ ] `hk-display-switch.service` AC ↔ battery monitor switch
- [ ] `hk-placement@local` window geometry restore
- [ ] `tilingshell` snapping, gaps, and shortcuts (`Super+Left/Right`)
- [ ] `Super+V` Clipboard History, `Print` Flameshot, `Super+Space` Bangla `ibus-avro`
- [ ] All `Super+Shift+*` shortcuts, Brave PWAs, Antigravity IDE, Obsidian, Ptyxis
- [ ] PipeWire audio/mic, Wi-Fi, Bluetooth, Steam + GameMode
- [ ] `hk-theme toggle`, `hk-mode premium/balanced/performance/restore`
- [ ] Compare `journalctl --user -b /usr/bin/gnome-shell` against Phase A baseline
- [ ] Capture post-apply benchmarks via `./v2/scripts/benchmark.sh`
