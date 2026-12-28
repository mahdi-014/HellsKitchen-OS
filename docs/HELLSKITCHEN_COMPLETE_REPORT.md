# HellsKitchen OS — Complete Workstation Report

**Generated:** 2026-12-28  
**Project Root:** `/home/mahdi/Ubuntu-Setup`  
**Status:** Production-ready daily AI & CS developer workstation (minor optional/manual follow-ups listed at the end)

> **Privacy note:** No passwords, tokens, SSID/BSSID, personal files, or public IP addresses are recorded in this report.

---

## 1. Hardware & Base OS
- **Machine:** Walton Tamarind EX7 Pro
- **CPU:** Intel Core i7-10510U (4 cores / 8 threads, Comet Lake `06-8e-0c`)
- **GPU:** Intel UHD Graphics Comet Lake GT2 (`i915`, `intel-media-va-driver-non-free 26.1.2+ds1-1` `iHD`, OpenGL, Vulkan, H.264/HEVC/VP9 hardware decode verified)
- **RAM / Storage:** 16 GB class RAM (`~14 GiB` usable) · 512 GB SATA SSD (`ext4`, `fstrim.timer` active, `~410+ GiB` free before `texlive-full`)
- **Displays:** Dual `1920×1080 @ 60 Hz` (`HDMI-2` primary + `eDP-1` built-in); display scaling is **user-managed**
- **OS & Session:** Ubuntu `26.04.1 LTS` (`resolute`), Kernel `7.0.0-56-generic`, GNOME Shell `50.1`, pure Wayland
- **Input / Audio:** FocalTech `FTCS1000:00 2808:0101` I2C-HID clickpad + external USB/2.4G mice; built-in speakers working + external C-Media USB sound card (audio troubleshooting **cancelled**, untouched)
- **Battery:** `70.08%` health (`25.365 Wh` / `36.195 Wh`), `6.07 W` avg (`8.55 W` peak)
- **Package Count (2026-12-28 check):** `2,224` dpkg packages / `80` manual APT (includes `texlive-full` and `google-chrome-stable`)

---

## 2. Desktop, Visuals & Multitasking (Phases 08, 09, 10, 19A–19D, 19H, 21)
- **Design System (`HYBRID — GRAPHITE FOCUS + BLUE GLASS`):** `#111113` primary, `#1C1C1E` opaque apps/terminal, `#2C2C2E` secondary, `#64A8FF` accent, `#F5F5F7` / `#A1A1AA` text; custom Graphite Blue wallpaper
- **Native Controls:** Right-side native `:minimize,maximize,close` approved (**Phase 19A.4**, `PASS=18 FAIL=0 WARN=0`; custom traffic-light GTK CSS removed)
- **Icons & Cursors:**
  - Phase 09 baseline verified (`PASS=27 FAIL=0 WARN=0`): `Papirus-Dark` + `Bibata-Modern-Ice 24px`
  - **Phase 21 Option A** applied marker found (`backups/phase21-whitesur-20261228-111221.tsv`): `WhiteSur-dark` + `WhiteSur-cursors` (`24px`), zero GTK/Libadwaita override, Dock kept at `42px` (live visual confirmation recommended)
- **Dock & Glass:** Ubuntu Dock `42px` floating pill (`#1c2434 @ 0.64`, `#64a8ff` dot, click-action **`minimize-or-previews`**); Blur My Shell v81 static blur on panel + dock only (`+2.2 MiB` RSS, `0` JS errors)
- **Window Management & Focus:** `center-new-windows=false` (smart placement), `tiling-popup-all-workspace=false`, Tiling Assistant `focus-hint=3` (`2px` `#64A8FF` border)
- **Typography:** `Inter 11` (UI/docs), `JetBrains Mono 11` (code/terminal), `Noto Sans Bengali` & `Noto Serif Bengali` (Bangla fallback & academic docs)
- **Keyboard Productivity (Phase 10, `PASS=17 FAIL=0 WARN=1`):**
  - `Super+Enter` Ptyxis · `Super+E` Files · `Super+B` Brave/browser · `Super+H` minimize · `Super+Shift+S` screenshot · `Alt+F4` close (`Super+Q` skipped for dock overlay)
  - `Super+Shift+A` Antigravity App · `Super+Shift+I` Antigravity IDE · `Super+Shift+C` ChatGPT · `Super+Shift+G` Gemini · `Super+Shift+H` Obscura
  - `Super+Shift+O` / `W` / `T` / `L` daily apps · `Super+Space` English/Bangla switching
- **Clipboard History (Phase 19H):** `clipboard-history@manouchehr` (EGO `#10613`) applied marker found (`backups/phase19h-clipboard-20261227-051453.tsv`); `Super+V` reserved for clipboard, `Super+M` kept for notifications; clipboard cache excluded from backups & Git
- **Lightshot / Wine (Phase 19H):** Audited & **skipped** (incompatible with native GNOME 50 Wayland dual monitors); native `Print` & `Super+Shift+S` preserved
- **Nautilus (Phase 19C, `PASS=22 FAIL=0 WARN=0`):** 10 total bookmarks (5 new dev/AI/academic/knowledge shortcuts, `0` duplicates), list-view preserved, `gnome-sushi 50.0`
- **Touchpad (Phase 19D, `PASS=10 FAIL=0 WARN=0`):** Tap-to-click, tap-and-drag, 2-finger scroll, `click-method='fingers'`, `accel-profile='adaptive'`, `natural-scroll=true`, `speed=0.0`, disable-while-typing `true` (external mice untouched)

---

## 3. Terminal, Git & Development (Phases 11, 12, 13)
- **Developer Terminal (Phase 11, `PASS=22 FAIL=0 WARN=0`):**
  - `Ptyxis 50.1` · `Bash` kept as login `$SHELL` (`28.2 ms` median) · `Zsh 5.9` in HellsKitchen Dev profile (`69.1 ms` median)
  - `Starship 1.22.1`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `zoxide`, `fzf`, `ripgrep`, `bat`, `btop`
- **Git & GitHub (Phase 12, `PASS=44 FAIL=0 WARN=0`):** `git 2.53.0`, `gh 2.46.0-4`, HTTPS authentication via system keyring, `HEAD` verification fixed
- **Programming Environment (Phase 13):** **`DEFERRED — ON-DEMAND INSTALLATION`** (scripts & templates preserved in `scripts/` and `templates/`; no extra languages/Docker/DBs installed prematurely)

---

## 4. Applications & Native Web Apps (Phases 14, 15, 19B, 19B.2, Chrome)
- **Browsers:** **Brave Browser `1.101.68` (default)** · **Google Chrome `159.0.8154.112-1`** (installed 2026-12-28) · Firefox preserved
- **AI & Dev Apps (Phase 14, `PASS=25 FAIL=0 WARN=0`):**
  - `antigravity-app 2.43.1` (`/opt/Antigravity/`)
  - **Antigravity Standalone IDE** repaired under protected `/opt/antigravity-ide` (`root:root`), AppArmor `userns` profile, `chrome-sandbox` kept **`0755` (NO setuid)**
  - `chatgpt 26.1218.51550` · `obscura` headless browser · `~/AI-Workspace/` with 15 reusable prompts
- **Daily Apps (Phase 15, `PASS=9 FAIL=0 WARN=1`):** `onlyoffice-desktopeditors 10.0.0-169`, `obsidian 1.16.2` (`~/Documents/Mahdi-Knowledge-Base/`), `vlc 3.0.23-1`, `localsend 1.19.1+66`, Telegram Desktop (`~/.local/opt/telegram/`), `gnome-sushi 50.0`
- **Native Brave PWAs:**
  - **Phase 19B.2 (`PASS=10 FAIL=0 WARN=2`):** WhatsApp & Gemini integrated via genuine `--app-id=` PWAs (old `--app=` URL launchers hidden with `NoDisplay=true`)
  - **Social PWAs (`scripts/19b-social-webapps.sh`):** Marker verified (`backups/phase19b-social-20261228-110159/`) for **YouTube** (`brave-agimnkijcaahngcdmfeangaknmldooml-Default.desktop`) and **Facebook** (`brave-kippjfofjhjlffjecoapiogbkgbpmgej-Default.desktop`)

---

## 5. Bangla Language Support (Phase 16)
- **Host Verification:** `PASS=13 FAIL=0 WARN=0`
- **Input Method:** `ibus-avro 1.2+git20230914-3` (official Ubuntu APT), `Super+Space` switching, English stays primary system language
- **Fonts:** `Noto Sans Bengali` & `Noto Serif Bengali` (Regular & Bold) verified for UI, ONLYOFFICE, and XeLaTeX/PDF rendering

---

## 6. Wi-Fi Speed Optimization (2026-12-28)
- **Hardware:** `Intel Wireless-AC 9462` (`wlp0s20f3`, `iwlwifi`, `QuZ-a0-jf-b0-77.ucode`), 5 GHz Ch 161 @ 80 MHz
- **Root Cause Found:** `Power save: on` (`wifi.powersave = 3`) & `iwlmvm.power_scheme = 2` (`balanced`)
- **Fix Applied (`scripts/wifi-optimize.sh --apply`):**
  - `/etc/NetworkManager/conf.d/99-hellskitchen-wifi-powersave-off.conf` (`wifi.powersave = 2`) — confirmed present
  - `/etc/modprobe.d/99-hellskitchen-iwlmvm-active.conf` (`options iwlmvm power_scheme=1`) — confirmed present
- **Verified Live Results:**
  - `Power save: off`, signal **`-44 dBm`**, link **`433.3 MBit/s` RX** (100% AC 9462 max!) / `390.0 MBit/s` TX
  - User Speedtest result (on ~40 Mbps plan): **`84.40 Mbps` down / `60.14 Mbps` up / `13 ms` ping**
- **One Pending Reboot Step:** `/sys/module/iwlmvm/parameters/power_scheme` currently reads `2` — will switch to `1` (`active`) automatically after the next reboot

---

## 7. Zero-Clutter LaTeX Setup (Phase 22, 2026-12-28)
- **Core Stack:** **`texlive-full 2025.20260124-1`** confirmed installed (`pdflatex`, `xelatex`, `lualatex`, `latexmk 4.87`, `bibtex`, `biber`, `fontspec`, `polyglossia`)
- **Zero-Clutter Config (`configs/latex/latexmkrc` + `scripts/22-latex-clean-setup.sh`):**
  - `$emulate_aux = 1`, `$aux_dir = "/tmp/latex-aux-$uid/$proj_hash"`, `$out_dir = '.'`, `-synctex=0`
  - Backup marker confirmed: `backups/phase22-latex-20261228-124017/`
  - Host test verified: project folder keeps **only** `main.tex`, `references.bib` (if used), and `main.pdf` — **zero** `.aux/.log/.bbl/.blg/.fls/.fdb_latexmk/.synctex.gz` clutter
  - Bangla `xelatex` compile verified
- **Editor Decision:** **TeXstudio confirmed removed** (`dpkg-query: no packages found matching texstudio`); LaTeX runs cleanly inside **Antigravity IDE** (with `LaTeX Workshop` extension)

---

## 8. Performance, Security & Maintenance (Phases 17A/B, 18/18B, 19E)
- **Performance (Phase 17B, `PASS=14 FAIL=0 WARN=0`):**
  - 120s idle CPU **`0.30%`**, GNOME Shell `0.05%`, AI background `0.02%`
  - Available RAM peak `11,570.2 MiB`, CPU temp `47°C → 36°C`, PSI `0.00`/`0.00`
  - Boot time `22.367s`, `0` failed systemd/user units, autostart empty
- **Security Hardening (Phase 18B):**
  - **UFW enabled (`PASS=6 FAIL=0 WARN=0`):** default deny incoming, allow outgoing, routed disabled, logging low, no global LocalSend exception
  - **AppArmor:** loaded (`242` profiles / `161` enforcing)
  - **SSH:** `~/.ssh` `700`, private key `600` · TCP listeners loopback-only · `wsdd` UDP `3702` verified legitimate
- **Unresolved Security Findings (Honest Status):**
  - **Intel GDS (`CVE-2022-40982`):** Reports `Vulnerable` (`intel-microcode 3.20260210.1ubuntu2`, rev `0x100`) — keep automatic updates on; do not disable SMT blindly
  - **MMIO:** Reports `SMT vulnerable`
  - **Secure Boot:** `disabled` (Setup Mode) — leave untouched until Live USB recovery media is prepared & BIOS enrollment checked
- **Critical Package Safety Warning:**
  - **Do NOT run `sudo apt autoremove` blindly** — `libflashrom1`, `libftdi1-2`, and `libjcat1` are reverse-dependencies of `fwupd` / `libfwupd3`

---

## 9. Backups & Recovery (Phase 20A–20B.3)
- **Baseline Backups:**
  - `backups/baseline-20261226-213620/` (`14/14` SHA-256 OK)
  - `backups/user-session-20261226-220719/` (`17/17` SHA-256 OK)
- **Timeshift Snapshots (`RSYNC`, internal `ext4`):**
  - `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`)
  - `2026-12-27_03-53-06` (`HellsKitchen-Final-Stable`)
- **Portable Self-Contained Recovery Archives (`backups/`):**
  - `portable-20261227-035251.tar.gz` (`32 KiB`, early historical)
  - `portable-20261227-035948.tar.gz` (`5.5 MiB`, historical)
  - `portable-20261227-040308.tar.gz` (`5.5 MiB`, `PASS=31 FAIL=0 WARN=0`)
  - `portable-20261227-040718.tar.gz` (`5.5 MiB`, Phase 20B.3; standalone isolated test `PASS=13 FAIL=0 WARN=5`, exit `0`)
  - Note: Phase 19H, 21, YouTube/Facebook PWAs, Chrome, Wi-Fi configs, and Phase 22 LaTeX happened **after** `040718` — run a fresh `scripts/20-backup.sh --apply` to capture them!

---

## 10. Pending Manual Checks & Optional Next Steps
- **Reboot once** so `iwlmvm.power_scheme` switches from `2` (`balanced`) → `1` (`active`)
- **Create one fresh portable backup** (`scripts/20-backup.sh --apply`) and copy it + a SHA-256 file to **external/off-disk storage**
- **Manual GUI confirmations (not provable from shell/sandbox):**
  - Bangla typing via `Super+Space` inside browser/editor/ONLYOFFICE
  - Independent Dock window grouping for WhatsApp, Gemini, YouTube, and Facebook PWAs
  - Physical touchpad gestures & `WhiteSur-dark` / `WhiteSur-cursors` appearance
  - Clipboard history (`Super+V`, `Super+M`, text/image copy, search, pin, auto-paste)
  - LocalSend LAN transfer test (add trusted-LAN `53317` UFW rule only if discovery is blocked)
- **Optional cleanup (after fresh external backup):**
  - Remove old unused `~/.local/opt/antigravity-ide` (`623 MB`, zero active refs) if still present
  - Prune old inactive Snap revisions if you want to reclaim space (`~3.3G` total snaps observed earlier)
