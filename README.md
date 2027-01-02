# HellsKitchen OS 2.0 — Liquid Glass Edition

> Complete, reversible, user-level **Liquid Glass** workstation setup for **Ubuntu 26.04.1 LTS (Resolute Raccoon)** on **GNOME Shell 50.1 (Wayland)** — built for the **Walton Tamarind EX7 Pro**.

![OS](https://img.shields.io/badge/OS-Ubuntu%2026.04.1%20LTS-E95420)
![Desktop](https://img.shields.io/badge/GNOME-50.1%20(Wayland)-4A86CF)
![Design](https://img.shields.io/badge/UI-Liquid%20Glass%20(%2364A8FF)-64A8FF)
![Mode](https://img.shields.io/badge/Default-Obsidian%20Dark%20%2B%20Balanced-1C1C1E)
![Status](https://img.shields.io/badge/Status-Production%20Ready-28C840)

---

## Table of Contents

1. [Overview](#1-overview)
2. [Verified Hardware & System Specs](#2-verified-hardware--system-specs)
3. [Repository Structure](#3-repository-structure)
4. [Liquid Glass Visual System](#4-liquid-glass-visual-system)
5. [Dark/Light Theme & Performance Mode Switchers](#5-darklight-theme--performance-mode-switchers)
6. [Preserved Extensions, Services & Features](#6-preserved-extensions-services--features)
7. [Keyboard Shortcuts](#7-keyboard-shortcuts)
8. [Full Setup & Installation Process](#8-full-setup--installation-process)
9. [GDM3 Power-On Login Screen (Option 1)](#9-gdm3-power-on-login-screen-option-1)
10. [Backup, Rollback & TTY Emergency Recovery](#10-backup-rollback--tty-emergency-recovery)
11. [Security, Optimizations & Deferred Items](#11-security-optimizations--deferred-items)
12. [Performance Benchmarks (Real Measured Values)](#12-performance-benchmarks-real-measured-values)
13. [Verification & Automated Tests](#13-verification--automated-tests)
14. [Known Upstream Quirks](#14-known-upstream-quirks)
15. [Third-Party Notices & MIT License Attribution](#15-third-party-notices--mit-license-attribution)

---

## 1. Overview

HellsKitchen OS 2.0 is a **UI-first, user-level upgrade** on top of the existing customized Ubuntu GNOME 50.1 Wayland desktop. It keeps the OS, kernel, Mutter Wayland compositor, graphics drivers, network/audio stacks, security policies, custom shortcuts, pinned apps, and gaming setup completely intact — zero distro swap, zero extra background daemons, zero fragile compositor replacements.

- **Two Cohesive Glass Themes:** **Obsidian Glass** (`HellsKitchen-Glass-Dark`, default) and **Frosted Pearl** (`HellsKitchen-Glass-Light`), sharing the `#64A8FF` Soft Blue accent and importing native upstream GNOME Shell 50 stylesheets.
- **Native Blur My Shell v81 Integration:** Reuses the existing `blur-my-shell@aunetx` extension via valid GSettings pipelines (`pipeline_default`, `pipeline_default_light`, `pipeline_dock`, `pipeline_dock_light`, `pipeline_liquid_glass`).
- **Unified Squircle Icon System:** `HellsKitchen-Icons-Dark` and `HellsKitchen-Icons-Light` provide 18 custom pure-SVG 1.1 (`128×128`) squircles + 4 symlinks, inheriting `WhiteSur-dark`/`WhiteSur-light` so all **58/58** visible applications resolve cleanly with concise labels (`0` missing, `0` names over 15 characters).
- **Zero-Daemon Controls:** `hk-theme` and `hk-mode` switch themes and visual blur profiles atomically without permanently running processes.
- **Safe & Reversible:** Dry-run by default (`--dry-run`), manifest-tracked installs, SHA-256 pre-migration backup, scoped & TTY-safe rollback, Timeshift snapshots, and self-contained portable recovery archive tools.
- **Full Developer Workstation:** `Ptyxis` + `Zsh` + `Starship`, `git`/`gh`, AI apps & Brave PWAs, Antigravity IDE (AppArmor `userns`, zero setuid), zero-clutter `texlive-full` LaTeX, Bangla `ibus-avro`, Wi-Fi power-save tuning, and UFW hardening.

> **Privacy Note:** `backups/`, `logs/`, credentials, tokens, browser profiles, clipboard caches, and public IPs are excluded by [`.gitignore`](.gitignore). Review `/home/mahdi` references in legacy numbered scripts under `scripts/` before reusing on another username; all reusable Liquid Glass (`scripts/install.sh`, `bin/`, etc.) and `recovery/` scripts avoid hardcoded user home paths.

---

## 2. Verified Hardware & System Specs

| Component | Verified Live State |
| :--- | :--- |
| **Laptop** | Walton Tamarind EX7 Pro |
| **CPU** | Intel Core `i7-10510U` (4 cores / 8 threads, Comet Lake `06-8e-0c`) |
| **GPU / Stack** | Intel UHD Comet Lake GT2 (`i915`, Mesa `26.2.4`, Vulkan `1.4.341`, VA-API `iHD 26.1.2`) |
| **RAM / Swap** | `15,168 MiB` usable RAM · `4,095 MiB` `/swap.img` (`0 MiB` used; no ZRAM) |
| **Displays** | `HDMI-2` `1920×1080 @ 100.003 Hz` (`scale=1.0`, primary) + `eDP-1` `1920×1080 @ 60.008 Hz` (`scale=1.0`) |
| **OS / Kernel** | Ubuntu `26.04.1 LTS` (`resolute`) · Kernel `7.0.0-56-generic` |
| **Desktop / Login** | GNOME Shell `50.1` · Mutter `50.1` (native Wayland) · `gdm3 50.3` |
| **Memory Tuning** | MGLRU enabled (`0x0007`) · `power-profiles-daemon` (`balanced`, untouched by `hk-mode`) |
| **Wi-Fi** | Intel Wireless-AC 9462 (`wlp0s20f3`), `wifi.powersave = 2`, `iwlmvm power_scheme = 1` |
| **Audio** | PipeWire `1.6.2` + WirePlumber `0.5.13` |
| **Battery** | `57.98%` capacity (`20.9874 Wh / 36.195 Wh`), `fstrim.timer` active *(updated 2027-01-02)* |
| **Storage** | `468G` ext4 `/` (`89G` used, `355G` free, `20%`) · `1.1G` `/boot/efi` (`1%`) |
| **Packages** | `2,420` dpkg total · `81` manual APT · `19` Snap packages |
| **Gaming** | Steam, `gaming-graphics-core26`, `gamemode 1.8.2` |
| **Security** | UFW active (deny incoming / allow outgoing) · AppArmor enforcing |

---

## 3. Repository Structure

Every cancelled experiment (such as the abandoned `hk-topbar-apps@local` / `hk-layout` top-bar app dock and Phase 19A traffic-light CSS), superseded script, nested `v2/` folder, and duplicate doc has been removed. Everything lives cleanly in one single top-level structure:

```text
Ubuntu-Setup/
├── README.md                          # Single authoritative guide (this file)
├── .gitignore                         # Excludes backups/, logs/, secrets & artifacts
├── applications/                      # 4 concise .desktop launchers with custom icons
├── assets/
│   └── icons/hellskitchen-facebook.svg# Custom #0866FF icon used by 19b-social-webapps.sh
├── bin/                               # CLIs: hk-mode, hk-theme, hk-theme-watch (event-driven sync)
├── configs/
│   ├── ai-workspace/Prompts/          # 15 reusable AI engineering & study prompts
│   ├── git/                           # Global gitignore & project ignore templates
│   ├── latex/latexmkrc                # Zero-clutter aux redirect to /tmp/latex-aux-...
│   ├── obsidian-vault/                # Home.md & 10 Obsidian Markdown templates
│   ├── ptyxis/hellskitchen-graphite.palette
│   ├── starship/starship.toml         # Minimal Starship prompt
│   └── zsh/hellskitchen.zsh           # Modular Zsh config (Bash kept as login $SHELL)
├── design-tokens/                     # tokens.json, dark.css, light.css
├── gtk/                               # Opaque-interior gtk-3.0 & gtk-4.0 stylesheets
├── icons/                             # HellsKitchen-Icons-{Dark,Light} + SVG/preview generators
├── profiles/                          # balanced.conf (default), premium.conf, performance.conf
├── recovery/
│   ├── setup.sh                       # Interactive standalone portable restore runner
│   ├── manifests/                     # applications.json, modules.json, exclusions.txt
│   ├── modules/                       # desktop, terminal, applications, input, restore-config
│   └── tests/test-recovery.sh         # Isolated fake-HOME backup/restore verification
├── scripts/                           # Unified installer, switch/audit/verify/rollback & phase scripts
│   ├── backup.sh, install.sh, rollback.sh, verify.sh, benchmark.sh, test-isolated.sh
│   ├── gdm-option1-apply.sh, gdm-option1-rollback.sh, patch-desktop-entries.py
│   ├── 08–12, 14–19h, 20, 22          # Desktop, terminal, git, AI/daily apps, Bangla, perf,
│   │                                  # security, IDE repair, PWAs, Nautilus, input, clipboard,
│   │                                  # portable backup, zero-clutter LaTeX
│   ├── new-project.sh                 # Scaffolds projects from templates/
│   └── wifi-diagnose.sh / wifi-optimize.sh
├── templates/                         # C, C++, CP, JS, TS, Node & Python starter templates
├── themes/                            # HellsKitchen-Glass-{Dark,Light} GNOME Shell 50 themes
└── wallpapers/                        # Procedural 4K Obsidian & Frosted Pearl PNGs + generator
```

Gitignored local directories (kept on disk, never pushed): `backups/` and `logs/`.

---

## 4. Liquid Glass Visual System

### Design Tokens
- **Accent:** Soft Blue `#64A8FF` (hover `#7EB8FF`, active `#4A90F0`).
- **Dark Theme (`HellsKitchen-Glass-Dark` — Elevated Midnight Slate):** Rich matte charcoal/slate surfaces (`#181C24` panel/dock, `#1E232D` popups, `#262C38` cards, `#3A4356` subtle top bevel, `#ECEFF4` primary text, `#6BA8FF` accent).
- **Light Theme (`HellsKitchen-Glass-Light` — Soft Mist, Zero Glare):** Calm dove-grey/off-white surfaces (`#E2E6ED` panel/dock, `#EAEDF2` popups, `#DFE3EB` cards, `#C8CFD9` borders, `#1F242E` soft charcoal text, `#3B6FD4` accent — engineered to avoid pure `#FFFFFF` eye fatigue).
- **Typography:** `Inter 11` (UI/docs), `JetBrains Mono 11` (code/terminal), `Noto Sans Bengali` & `Noto Serif Bengali` (Bangla rendering).
- **Window Controls:** Native right-side `:minimize,maximize,close` (zero fragile GTK traffic-light CSS).

### Desktop Surfaces
| Surface | Implementation |
| :--- | :--- |
| **Top Panel** | Slim floating matte bar (`28px` height, `4px 8px 0 8px` margin, `9px` radius, `14px` status icons, crisp `1px` border + subtle top bevel). Uses `!important` overrides to beat Ubuntu's `Yaru` `#131313` dark-panel lock in Light Mode. |
| **Bottom Floating Dock** | Preserves `ubuntu-dock@ubuntu.com` with pinned apps, rounded matte pill (`15px` radius), `#6BA8FF` / `#3B6FD4` running dots, and tight icon spacing (`!important` overrides scoped under `#dashtodockContainer.bottom #dash` prevent App Grid `.overview-tile` padding from bloating dock gaps). |
| **Quick Settings & Popups** | Rounded glass cards, toggles, sliders, calendar, notification banners, OSDs, and menus with `preserve-shell-theme=true` and readable contrast. |
| **Overview, Search & App Grid** | Glass cached-wallpaper Overview blur (replacing flat grey), Spotlight-style rounded `.search-entry`, glass `.app-folder` / `.app-folder-dialog` cards, and rounded `.workspace-background`. |
| **Lock Screen (`Super+L`)** | `.unlock-dialog` glass styling + Blur My Shell `lockscreen` blur enabled in `balanced` and `premium` modes (disabled in `performance` mode or via `rollback.sh --lockscreen-only`). |
| **GTK3 / GTK4 / Libadwaita** | Adaptive GTK 4.22 + Libadwaita 1.9 `@media (prefers-color-scheme)` CSS (`~/.config/gtk-{3,4}.0/gtk.css`) + managed `settings.ini` (`# hellskitchen-v2-managed` guard). Already-open Nautilus, Settings & Ptyxis switch Light ↔ Dark instantaneously with zero reopen. |
| **Qt Policy** | Keeps system `qt5-gtk-platformtheme` and `qt6-gtk-platformtheme` untouched with zero forced `QT_QPA_PLATFORMTHEME` overrides (`qt5ct`/`qt6ct`/`Kvantum` deferred unless a concrete Qt app defect appears). |
| **Original 4K Wallpapers** | `wallpapers/hellskitchen-obsidian-glass-4k.png` (Midnight Charcoal + Sapphire Rim) and `wallpapers/hellskitchen-frosted-pearl-4k.png` (Soft Dove-Grey Mist), synthesized by `wallpapers/generate-wallpapers.py` (NumPy + Pillow, layered sculptural silk ribbons with fine anti-banding grain). |

### Unified Icon System & Desktop Overrides
- **Themes:** `icons/HellsKitchen-Icons-Dark` and `icons/HellsKitchen-Icons-Light` (`index.theme` inherits `WhiteSur-dark`/`WhiteSur-light` → `Papirus-Dark` → `hicolor`).
- **Custom Pure-SVG 1.1 Squircles (`128×128`, zero `rgba()` for `librsvg`/ImageMagick safety):** 18 original icons (`antigravity-app`, `antigravity-ide`, `chatgpt`, `hellskitchen-facebook`, `hellskitchen-gemini`, `hellskitchen-whatsapp`, `hellskitchen-youtube`, `hk-config`, `hk-firmware`, `hk-imagemagick`, `hk-mode-balanced`, `hk-mode-performance`, `hk-mode-premium`, `hk-prerex`, `hk-security`, `hk-texdoctk`, `hk-theme-toggle`, `hk-vprerex`) + 4 symlinks (`display-im7.q16`, `prerex`, `texdoctk`, `vprerex`).
- **Non-Destructive `.desktop` Overrides (`scripts/patch-desktop-entries.py`):** Writes user-level overrides under `~/.local/share/applications/` modifying only `Name=` (concise labels ≤15 chars) and `Icon=` (theme-resolved names fixing Snap absolute paths and missing icons), preserving 100% of `Exec=`, `Actions=`, `MimeType=`, `StartupWMClass=`, and `Categories=`.
- **Verified Resolution:** `58/58` visible apps resolve cleanly in both Dark and Light (`17` HellsKitchen custom, `41` WhiteSur, `0` missing, `0` names >15 chars).
- **Regenerating icons or preview sheets:** `python3 icons/generate-icons.py` and `python3 icons/render-preview.py`.

---

## 5. Dark/Light Theme & Performance Mode Switchers

Both tools are pure Bash scripts installed to `~/.local/bin/` with **zero background daemons** and desktop launchers in `applications/`:

### `hk-theme` + `hk-theme-watch.service`
Switch from **anywhere** — GNOME **Settings → Appearance**, **Quick Settings → Dark Style**, or **`hk-theme toggle`**:
```bash
hk-theme dark      # Midnight Slate Dark (prefer-dark, Yaru-blue-dark, HellsKitchen-Icons-Dark, GTK3/4/Shell + silk wallpaper)
hk-theme light     # Soft Mist Light     (prefer-light, Yaru-blue, HellsKitchen-Icons-Light, GTK3/4/Shell + silk wallpaper)
hk-theme toggle    # Atomically switch Dark <-> Light
hk-theme status    # Show current color-scheme, gtk/icon/shell themes & wallpaper URIs
```
Event-driven `bin/hk-theme-watch` (`hk-theme-watch.service`, `gsettings monitor`, **`~1.4M` RAM**, zero polling) automatically keeps GNOME Shell, icons, GTK3/4 `settings.ini`, and wallpapers synchronized whenever GNOME's native Light/Dark toggle is clicked.

### `hk-mode`
```bash
hk-mode balanced     # DEFAULT: zero blur shaders (solid matte), smooth animations, lowest GPU/battery overhead
hk-mode premium      # Optional Liquid Glass (pipeline_liquid_glass refraction/noise, dynamic popup blur)
hk-mode performance  # Gaming/heavy tasks: disables blur & animations + Tiling Shell preview blur
hk-mode restore      # Restores pre-mode visual baseline recorded in ~/.local/state/hellskitchen-v2/
hk-mode status       # Shows live mode, blur flags & untouched power-profile state
```

| Setting | `balanced` *(default — Matte)* | `premium` *(optional Glass)* | `performance` |
| :--- | :---: | :---: | :---: |
| `enable-animations` | `true` | `true` | `false` |
| `tilingshell` preview blur | `false` | `true` | `false` |
| Panel blur / pipeline | `false` (matte) | static (`pipeline_liquid_glass`) | `false` |
| Dock blur / pipeline | `false` (matte) | static (`pipeline_liquid_glass`) | `false` |
| Popup blur / `static-blur` | `false` (matte) | `true` (`static=false`) | `false` |
| Overview / Appfolder blur | `false` (matte) | `true` | `false` |
| Lockscreen blur | `false` (matte) | `true` | `false` |
| App interior blur | `false` | `false` | `false` |
| `power-profiles-daemon` | **Untouched** | **Untouched** | **Untouched** |

All three profiles declare every overlapping Blur My Shell v81 key explicitly so switching `premium` → `balanced` → `performance` never leaves stale pipeline values behind.

---

## 6. Preserved Extensions, Services & Features

- **Active GNOME Extensions (6):**
  - `ubuntu-dock@ubuntu.com` (bottom floating matte dock, 9 favorites: Files, WhatsApp, Facebook, YouTube, Firefox, Brave, Chrome, Antigravity IDE, Ptyxis)
  - `blur-my-shell@aunetx` (v81)
  - `tilingshell@ferrarodomenico.com` (v18.0 — replaces disabled `tiling-assistant@ubuntu.com`)
  - `hk-placement@local` (per-app geometry restore via `~/.local/share/hk-desktop-v1/positions.json`)
  - `clipboard-history@manouchehr` (`Super+V`, max 25 items, cache never backed up)
  - `user-theme@gnome-shell-extensions.gcampax.github.com` (`50.0-1`, official Ubuntu package)
- **Disabled Extensions:** `ding@rastersoft.com`, `tiling-assistant@ubuntu.com`
- **User Services:**
  - `hk-display-switch.service` (`~/.local/share/hk-desktop-v1/watch.py` — automatic AC dual-monitor `100 Hz + 60 Hz` ↔ battery `eDP-1` switching)
  - `hk-theme-watch.service` (`~/.local/bin/hk-theme-watch` — event-driven Light/Dark sync across Shell, icons, GTK3/4 & wallpapers, `~1.4M` RAM)
- **Wi-Fi Tuning (`scripts/wifi-optimize.sh`):** Disabled Intel AC 9462 power save (`wifi.powersave = 2` + `iwlmvm power_scheme = 1`), verified `433.3 MBit/s` link rate and `84.40 Mbps` down / `60.14 Mbps` up / `13 ms` ping on a ~40 Mbps line.
- **Terminal & Git:** `Ptyxis 50.1` (Graphite palette) + `Zsh 5.9` (`69.1 ms`) + `Starship 1.22.1`, `zoxide`, `fzf`, `ripgrep`, `bat`, `btop` (`Bash` kept as login `$SHELL`), `git 2.53.0` + `gh 2.46.0-4`.
- **AI, Browsers & PWAs:** Brave (default), Google Chrome, Firefox, Antigravity Standalone IDE (`/opt/antigravity-ide`, AppArmor `userns`, `chrome-sandbox` `0755` — no setuid), native Brave `--app-id=` PWAs for WhatsApp, Gemini, YouTube, and Facebook (`assets/icons/hellskitchen-facebook.svg`). *(ChatGPT Desktop and Antigravity App removed — IDE kept standalone.)*
- **Daily Apps & Language:** ONLYOFFICE, Obsidian (+ `configs/obsidian-vault/`), VLC, LocalSend, Telegram Desktop, GNOME Sushi, `ibus-avro` phonetic Bangla (`Super+Space`), `Noto Sans/Serif Bengali`.
- **Zero-Clutter LaTeX (`scripts/22-latex-clean-setup.sh`):** `texlive-full` + `configs/latex/latexmkrc` routes all aux files to `/tmp/latex-aux-$uid/$proj_hash` so project folders keep only `.tex`, `.bib`, and `.pdf` (TeXstudio removed; runs in Antigravity IDE).
- **Gaming:** Steam snap (`1.0.0.87`), `gaming-graphics-core26`, `gamemode 1.8.2`.

---

## 7. Keyboard Shortcuts

Verified directly from live `dconf`:

| Shortcut | Action | Command / Notes |
| :--- | :--- | :--- |
| **`Super`** | Overview & Search | Native GNOME Spotlight-style search |
| **`Super + A`** | Application Grid | Glass folders & unified icons |
| **`Super + Enter`** | Ptyxis Terminal | Also `Ctrl + Alt + T` |
| **`Super + E`** | Files (Nautilus) | 10 workspace bookmarks |
| **`Super + B`** | Default Browser (Brave) | GNOME `www` binding |
| **`Super + V`** | Clipboard History | `clipboard-history@manouchehr` (`Super+M` kept for notifications) |
| **`Super + Space`** | Input Language Switch | English ↔ Bangla (`ibus-avro`) |
| **`Super + L`** | Lock Screen | `.unlock-dialog` glass lock screen |
| **`Super + H`** | Minimize Window | Native GNOME |
| **`Alt + F4`** | Close Window | Keeps `Super + Q` free for dock overlay |
| **`Super + Tab` / `Alt + Tab`** | Switch Apps / Windows | Native GNOME |
| **`Print`** | Flameshot GUI | `hk-flameshot` (`/usr/bin/flameshot gui`) |
| **`Super + Shift + I`** | Antigravity IDE | `/opt/antigravity-ide/antigravity-ide` |
| **`Super + Shift + G`** | Gemini PWA | Brave `--app-id=gdfaincndogidkdcdkhapmbffkckdkhn` |
| **`Super + Shift + H`** | GitHub | `xdg-open https://github.com` |
| **`Super + Shift + O`** | Obsidian | `/usr/bin/obsidian` |
| **`Super + Shift + W`** | WhatsApp PWA | Brave `--app-id=hnpfjngllnobngcgfapefoaidbinmjnm` |
| **`Super + Shift + T`** | Telegram Desktop | `~/.local/opt/telegram/Telegram` |
| **`Super + Shift + L`** | LocalSend | `/usr/bin/localsend_app` |
| **`Super + 1…9`** | Dock Quick Launch | Pinned Ubuntu Dock favorites |
| **3-Finger Swipe** | Overview / Workspaces | Native Wayland touchpad gestures |

---

## 8. Full Setup & Installation Process

### A. Fresh HellsKitchen OS 2.0 Install (On Ubuntu 26.04.1 LTS / GNOME 50)

```bash
# 1. Clone repository
git clone https://github.com/mahdi-014/HellsKitchen-OS.git ~/Ubuntu-Setup
cd ~/Ubuntu-Setup

# 2. Install base icon theme (inherited by HellsKitchen-Icons-{Dark,Light}) & Windows-style cursor theme
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git /tmp/ws-icons
/tmp/ws-icons/install.sh -d ~/.local/share/icons -a -t default
git clone --depth 1 https://github.com/yeyushengfan258/We10XOS-cursors.git /tmp/we10x-cursors
mkdir -p ~/.local/share/icons/We10XOS-cursors && cp -a /tmp/we10x-cursors/dist/. ~/.local/share/icons/We10XOS-cursors/
ln -sfn size_hor ~/.local/share/icons/We10XOS-cursors/cursors/ew-resize
ln -sfn size_ver ~/.local/share/icons/We10XOS-cursors/cursors/ns-resize
mkdir -p ~/.icons/default && printf '[Icon Theme]\nName=Default\nInherits=We10XOS-cursors\n' > ~/.icons/default/index.theme
gsettings set org.gnome.desktop.interface cursor-theme 'We10XOS-cursors'
rm -rf /tmp/ws-icons /tmp/we10x-cursors

# 3. Install core official Ubuntu dependency (GNOME Shell 50 User Themes)
sudo apt update && sudo apt install gnome-shell-extension-user-theme

# 4. Create verified SHA-256 pre-migration backup
./scripts/backup.sh

# 5. Preview changes (dry-run is the DEFAULT — modifies zero files)
./scripts/install.sh --dry-run

# 6. Apply HellsKitchen OS 2.0 (Balanced Mode + Obsidian Glass Dark)
./scripts/install.sh --apply --mode balanced --theme dark
#    (Optional flags: --no-lockscreen | --component <tokens|themes|icons|desktop|gtk|wallpapers|bin|launchers|mode> | --status)

# 7. If user-theme was newly installed, log out and back in once to activate it in live GNOME Shell.
#    Then verify:
./scripts/verify.sh
```

### B. Useful Existing Workstation Scripts (`scripts/` & `recovery/`)

```bash
# Portable self-contained workstation backup & verify (0700 dir, 0600 archive + SHA-256)
./scripts/20-backup.sh --apply
./scripts/20-backup-verify.sh

# Standalone portable recovery runner (from repo or extracted portable archive)
./recovery/setup.sh --audit
./recovery/setup.sh --dry-run
./recovery/setup.sh --verify

# Optional workstation helpers (default to read-only / dry-run where supported)
./scripts/wifi-optimize.sh --verify
./scripts/22-latex-clean-setup.sh --verify
./scripts/19b-social-webapps.sh --dry-run --facebook
./scripts/new-project.sh
```

---

## 9. GDM3 Power-On Login Screen (Option 1)

GDM3 uses **Option 1** — official Ubuntu 26.04 dconf defaults compiled via `/usr/share/gdm/generate-config`, with **zero edits** to `gdm.css`, `gdm-theme.gresource`, or `/etc/gdm3/greeter.dconf-defaults`.

- **Applied settings:** `prefer-dark`, Soft Blue accent, `Inter 11` / `JetBrains Mono 11`, `We10XOS-cursors` (`24px`, Windows-style white arrow, blue loading ring & crisp I-beam; fallback `WhiteSur-cursors`), `Papirus-Dark` (or `WhiteSur-dark` if installed system-wide), `12h` clock with weekday & battery %, and Obsidian 4K wallpaper path copied to `/usr/share/backgrounds/hellskitchen/`.
- **Honest limitation:** Stock Ubuntu 26.04 `gdm.css` keeps `#lockDialogGroup { background-color: #222226; }`, so the power-on login box background remains dark grey `#222226` while font, cursor, clock, dark mode, and accent match HellsKitchen. (Replacing that solid color requires unpacking/rebuilding `gdm-theme.gresource`, intentionally avoided for upgrade safety.)

```bash
# Preview (no sudo)
./scripts/gdm-option1-apply.sh --dry-run

# Apply
sudo ./scripts/gdm-option1-apply.sh --apply

# Roll back cleanly to stock Ubuntu 26.04 GDM3 defaults
sudo ./scripts/gdm-option1-rollback.sh
```

---

## 10. Backup, Rollback & TTY Emergency Recovery

### Existing Local Safety Points (Host)
- **Pre-migration v2 backup:** `backups/v2-pre-migration-20261230-112129` (`356 files`, SHA-256 verified OK).
- **Timeshift RSYNC snapshots:** `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`), `2026-12-27_03-53-06` (`HellsKitchen-Final-Stable`), `2026-12-30_11-37-26` (`HellsKitchen-Pre-v2`).
- **GDM3 Option 1 original backup:** `/var/backups/hellskitchen-gdm/greeter.dconf-defaults.orig`.

### Rollback Commands
```bash
# Scoped UI rollback (removes ONLY v2-managed files & restores v2 dconf keys)
bash ~/Ubuntu-Setup/scripts/rollback.sh --scoped --dry-run
bash ~/Ubuntu-Setup/scripts/rollback.sh --scoped

# Disable lockscreen blur only (instant Super+L fallback)
bash ~/Ubuntu-Setup/scripts/rollback.sh --lockscreen-only

# Full pre-migration backup recovery (verifies SHA-256 before restoring)
bash ~/Ubuntu-Setup/scripts/rollback.sh --full

# GDM3 Option 1 rollback
sudo ~/Ubuntu-Setup/scripts/gdm-option1-rollback.sh
```

### TTY Emergency Recovery (If GNOME Fails to Load)
Press **`Ctrl + Alt + F3`**, log in, and run:
```bash
bash ~/Ubuntu-Setup/scripts/rollback.sh --scoped
# Emergency quick reset (temporarily disables all user extensions):
dbus-run-session -- gsettings set org.gnome.shell disable-user-extensions true
```

---

## 11. Security, Optimizations & Deferred Items

- **Preserved Hardening:** UFW active (deny incoming, allow outgoing, low logging), AppArmor enforcing, Antigravity IDE sandboxed via AppArmor `userns` (`chrome-sandbox` `0755`, no setuid), `~/.ssh` `0700`, private keys `0600`.
- **Unresolved Hardware/Firmware Findings (Honest Status):**
  - Intel **GDS (`CVE-2022-40982`)**: reports `Vulnerable` (`intel-microcode` rev `0x100`) — keep automatic updates on; do not disable SMT blindly.
  - **MMIO**: reports `SMT vulnerable`.
  - **Secure Boot**: disabled (Setup Mode) — leave untouched until Live USB recovery media is prepared and BIOS enrollment is checked.
- **Critical APT Safety Warning:** **Never run `sudo apt autoremove` blindly** — `libflashrom1`, `libftdi1-2`, and `libjcat1` are reverse-dependencies of `fwupd` / `libfwupd3`.
- **Deferred (Intentionally Not Applied):**
  - `ZRAM` (`systemd-zram-generator`): `0 MiB` swap used with `~12.2 GiB` available RAM.
  - `qt5ct` / `qt6ct` / `Kvantum`: existing GTK Qt platform themes already work cleanly.
  - Live animated wallpapers (`mpv`): skipped to preserve battery & GPU headroom at `100 Hz + 60 Hz`.

---

## 12. Performance Benchmarks (Real Measured Values)

Every figure below is an actual measured reading from this host — no fabricated FPS or RAM gains.

| Scenario | Raw Log | Window | Sys CPU Avg | `gnome-shell` CPU *(1 core)* | `gnome-shell` RSS | RAM Used | RAM Available | `x86_pkg_temp` | Notes |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| **Historical Dec 28 pure-idle** | *(v1 baseline)* | 120s | `0.30%` | `0.05%` | — | — | `11,570.2 MiB` | `47 → 36°C` | Reference only (no Antigravity/ChatGPT) |
| **BEFORE (active snapshot)** | — | 10s | `19.98%` | `7.40%` | `294.4 MiB` | `7,711 MiB` | `7,456 MiB` | `60.0°C` | Chrome, Brave, ChatGPT & Antigravity open |
| **BEFORE (controlled-idle)** | `logs/v2-bench-before-120s.txt` | 120s | `4.51%` | `7.32%` | `297.8 MiB` | `4,454 MiB` | `10,713 MiB` | `40.0°C` | ChatGPT + Antigravity/`agy` open |
| **AFTER — BALANCED** *(default)* | `logs/v2-bench-modes-compare.txt` | 45s | `7.57%` | `10.49%` | `373.9 MiB` | `2,971 MiB` | `12,196 MiB` | `43.0°C` | Antigravity/`agy` open; ChatGPT closed |
| **AFTER — PREMIUM** | `logs/v2-bench-modes-compare.txt` | 45s | `4.08%` | `6.56%` | `375.2 MiB` | `2,926 MiB` | `12,241 MiB` | `43.0°C` | Same session; settled lower CPU |
| **AFTER — PERFORMANCE** | `logs/v2-bench-modes-compare.txt` | 45s | `14.31%`* | `12.56%`* | `376.4 MiB` | `4,450 MiB`* | `10,717 MiB`* | `44.0°C` | \*Confounded: RAM jumped `+1.5 GiB` mid-window from desktop/app activity |

- **RSS spread across modes:** `~2.5 MiB` (`373.9` → `376.4 MiB`).
- **RSS delta vs pre-migration:** `+~76 MiB` (`297.8` → `373.9 MiB`), driven by `user-theme` CSS + `3840×2160` wallpaper textures, with **`12.2 GiB` available RAM** and **`0 MiB` swap used**.
- **Standalone pure-idle benchmark** (close Antigravity first for an apples-to-apples run vs Dec 28):
  ```bash
  ~/Ubuntu-Setup/scripts/benchmark.sh pure-idle 120 | tee ~/Ubuntu-Setup/logs/v2-bench-pure-idle.txt
  ```

---

## 13. Verification & Automated Tests

```bash
# Live system & regression verification (read-only)
./scripts/verify.sh

# Isolated fake-HOME test suite (install, idempotency, hk-mode, hk-theme, rollback, unmanaged css guard)
./scripts/test-isolated.sh

# Isolated portable recovery archive & tamper/traversal test suite
./recovery/tests/test-recovery.sh

# Dry-run check
./scripts/install.sh --dry-run
```

---

## 14. Known Upstream Quirks

- **`blur-my-shell@aunetx` (`shared_backgrounds.js:66`, `monitor is undefined`):** Can log a harmless `JS ERROR` during rapid theme/mode switches when `popup.static-blur=true`. Workaround if ever bothersome: set `org.gnome.shell.extensions.blur-my-shell.popup static-blur false` (or use `hk-mode premium` / `performance`).
- **`ubuntu-dock@ubuntu.com`:** Upstream occasionally logs disposed `FolderIcon` (`is not part of the IconGrid`) or `this.label is null` tooltip traces (pre-existing, harmless to desktop usability).

---

## 15. Third-Party Notices & MIT License Attribution

HellsKitchen OS 2.0 builds natively on **Ubuntu 26.04.1 LTS** and **GNOME Shell 50.1**, taking visual and UX design inspiration from [Spidermonkey1234/gleam-os](https://github.com/Spidermonkey1234/gleam-os) (**design inspiration only** — zero GleamOS binaries, system scripts, `gleamd`, APT pins, GRUB/initramfs hooks, sysctl configs, or bundled photographs are redistributed).

### GleamOS MIT License

```text
MIT License

Copyright (c) 2026 GleamOS Contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### Existing Components Configured (Not Vendored / Not Modified)

| Component | Upstream | License | How Used |
| :--- | :--- | :--- | :--- |
| **GNOME Shell 50.1 base theme** | GNOME Project / Red Hat | LGPL-2.1+ | Imported via CSS `@import` at runtime |
| **Blur my Shell** (`v81`) | aunetx / contributors | GPL-3.0 | Configured via GSettings / dconf pipelines |
| **Tiling Shell** (`v18.0`) | Domenico Ferraro | GPL-2.0 | Preserved; only preview-blur flags toggled in `hk-mode` |
| **Ubuntu Dock** | Canonical / Michele G. | GPL-2.0+ | Preserved; styled via User Theme CSS |
| **Clipboard History** | M-ghalevand | Open source (EGO) | Preserved untouched |
| **WhiteSur Icon Theme** | vinceliuice | GPL-3.0 | Inherited / reused in-place from `~/.local/share/icons/` |
| **We10XOS Cursors** | yeyushengfan258 | GPL-3.0 | Installed in `~/.local/share/icons/We10XOS-cursors/` (`~/.icons/default/`) |
| **Inter / JetBrains Mono / Noto Bengali** | Rasmus Andersson / JetBrains / Google | SIL OFL 1.1 | System-installed fonts |

### Original HellsKitchen OS 2.0 Assets
All files under `themes/`, `icons/`, `gtk/`, `wallpapers/`, `design-tokens/`, `profiles/`, `bin/`, `applications/`, `configs/`, `recovery/`, `scripts/`, `templates/`, and `assets/icons/hellskitchen-facebook.svg` are original workstation configuration files created for HellsKitchen OS.

---

## 16. Live System & Home Folder Layout Snapshot (2027-01-02)

Privacy-safe map of the current live workstation organization (no personal file contents, credentials, or tokens recorded).

### Home Directory Layout (`~`)
```text
~/
├── AI-Workspace/                # Experiments, Notes, Templates, Prompts/{Academic,Automation,Debugging,Programming,Research,Software-Engineering,UI-UX}
├── Applications/                # arduino-ide_2.3.11_Linux_64bit.AppImage
├── Desktop/                     # 3 Brave PWA .desktop launchers (YouTube, WhatsApp, Facebook)
├── Development/                 # Academic/, AI/, OpenSource/, Personal/, Playground/, Practice/, Python/, Web/
├── Documents/
│   ├── Mahdi-Knowledge-Base/    # Obsidian vault (00-Inbox .. 12-Archive, Home.md)
│   ├── Obsidian Vault/          # Default starter vault
│   └── Codex/                   # Dated archives (2026-12-27, 2026-12-28, 2026-12-30)
├── Downloads/                   # Local installers, PDFs, archives & helper scripts
├── Pictures/                    # Graphite-Blue-4K.png + Screenshots/
├── Music/, Public/, Templates/  # Empty
├── Videos/                      # Media storage
├── Ubuntu-Setup/                # This Git repository (main)
├── snap/                        # Snap user data
├── .local/
│   ├── bin/                     # hk-mode, hk-theme, hk-theme-watch, obscura, python -> /usr/bin/python3
│   ├── opt/                     # telegram (active), antigravity-ide (stale leftover; active IDE is /opt/antigravity-ide)
│   ├── share/
│   │   ├── applications/        # 33 .desktop entries (IDE, Brave PWAs, hk-*, Steam, Wine, icon/label overrides)
│   │   ├── gnome-shell/extensions/  # blur-my-shell@aunetx, clipboard-history@manouchehr, hk-placement@local, tilingshell@ferrarodomenico.com
│   │   ├── hellskitchen-v2/     # design-tokens/, gtk/, profiles/, wallpapers/
│   │   ├── hk-desktop-v1/       # before.json, dual, positions.json, watch.py
│   │   ├── icons/               # HellsKitchen-Icons-{Dark,Light}, We10XOS-cursors, WhiteSur*, hicolor
│   │   └── themes/              # HellsKitchen-Glass-{Dark,Light}
│   └── state/hellskitchen-v2/   # current-mode, current-theme, install-backups/, install-manifest.tsv, pre-install-dconf.tsv, pre-mode-state.tsv
└── .config/systemd/user/        # hk-display-switch.service, hk-theme-watch.service (both enabled & running)
```

### Nautilus Sidebar Bookmarks
`Documents` · `Music` · `Pictures` · `Videos` · `Downloads` · `AI Workspace` · `Development` · `Academic` · `Personal Projects` · `Knowledge Base`

### System App Locations & Health
- **`/opt/`:** `Obsidian`, `antigravity-ide`, `brave.com`, `google` (Chrome), `localsend_app`, `onlyoffice`
- **Removed (Verified Absent):** `chatgpt`, `antigravity-app` (APT sources removed)
- **`/etc/apt/sources.list.d/`:** `brave-browser-release.sources`, `google-chrome.sources`, `ubuntu.sources`, `ubuntu.sources.curtin.orig`
- **`/usr/share/gdm/dconf/`:** `00-upstream-settings`, `90-debian-settings`, `95-hellskitchen-gdm`
- **Snaps (`19`):** `arduino` (`1.8.19`), `bare`, `core24`, `core26`, `desktop-security-center`, `firefox` (`162.0.2-1`), `firmware-updater`, `gaming-graphics-core26`, `gnome-46-2404`, `gnome-core26`, `gtk-common-themes`, `hwctl`, `icon-theme-papirus`, `mesa-2404`, `mesa-2604`, `prompting-client`, `snap-store`, `snapd` (`2.78`), `snapd-desktop-integration`
- **Live State:** `dark` / `balanced` (zero blur) · `We10XOS-cursors` (`24px`) · `0` failed systemd/user units
- **Optional Cleanup Notes:** Stale `~/.local/opt/antigravity-ide`, old installers in `~/Downloads/`, duplicate `arduino` snap vs AppImage, and unused `~/.codex/` / `~/Documents/Codex/` / starter `Obsidian Vault/`. Monitor `BAT0` health (`57.98%`).
