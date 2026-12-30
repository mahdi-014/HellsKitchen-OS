# HellsKitchen OS — Ubuntu 26.04.1 LTS Workstation Setup

> Reproducible, lightweight, macOS-inspired AI & CS developer workstation configuration for **Ubuntu 26.04.1 LTS (Resolute Raccoon)** on **GNOME Shell 50.1 (Wayland)** — built for the **Walton Tamarind EX7 Pro**.

![OS](https://img.shields.io/badge/OS-Ubuntu%2026.04.1%20LTS-E95420)
![Desktop](https://img.shields.io/badge/GNOME-50.1%20(Wayland)-4A86CF)
![Theme](https://img.shields.io/badge/Design-Graphite%20Focus%20%2B%20Blue%20Glass-64A8FF)
![Status](https://img.shields.io/badge/Status-Production%20Ready-28C840)

---

## Overview

This repository documents, scripts, and automates the complete customization of a fresh Ubuntu 26.04.1 LTS workstation with a strict focus on **stability, responsiveness, low overhead, recoverability, and clean minimalism**.

- **Visual Direction:** `HYBRID — GRAPHITE FOCUS + BLUE GLASS` (`#111113` / `#1C1C1E` / `#2C2C2E` / `#64A8FF` accent) with static blur restricted strictly to the floating Dock and top panel.
- **Native Controls:** Right-side native `:minimize,maximize,close` window buttons (zero fragile GTK CSS overrides).
- **Icons & Cursors:** `Papirus-Dark` + `Bibata-Modern-Ice` baseline, optional user-level `WhiteSur-dark` + `WhiteSur-cursors` (`24px`, Option A — no GTK/Libadwaita theme override).
- **Developer Terminal:** `Ptyxis 50.1` + `Zsh 5.9` (`69.1 ms`) + `Starship 1.22.1` + `zoxide`, `fzf`, `ripgrep`, `bat`, `btop` (`Bash` kept as login `$SHELL`).
- **AI & Web App Workflow:** Brave (default), Google Chrome, ChatGPT Desktop, Antigravity App, Antigravity Standalone IDE (AppArmor `userns` sandbox, no setuid), Obscura, and native Brave `--app-id=` PWAs for WhatsApp, Gemini, YouTube, and Facebook (with latest `#0866FF` circular icon).
- **Daily Productivity:** ONLYOFFICE, Obsidian (+ vault templates), VLC, LocalSend, Telegram Desktop, GNOME Sushi, Clipboard History (`clipboard-history@manouchehr`), and `ibus-avro` Bangla + English support.
- **Zero-Clutter LaTeX:** `texlive-full` + `latexmkrc` routing all auxiliary files to `/tmp/latex-aux-...` for **Antigravity IDE (`LaTeX Workshop`)** — project folders keep only `.tex`, `.bib`, and `.pdf` (TeXstudio removed).
- **Wi-Fi Throughput Tuning:** Intel AC 9462 power-save disabled (`wifi.powersave = 2` + `iwlmvm power_scheme=1`), delivering `433.3 MBit/s` link rate and `84.40 Mbps` down / `60.14 Mbps` up / `13 ms` ping on a ~40 Mbps plan.
- **Security & Recovery:** UFW active (deny incoming, allow outgoing), AppArmor enforcing, Timeshift RSYNC snapshots, and a self-contained portable backup/recovery toolkit.

> **Privacy:** Personal backups, archives, logs, credentials, tokens, browser data, clipboard caches, and public IPs are strictly excluded via [`.gitignore`](.gitignore). Review hardcoded `/home/mahdi` paths in scripts before reusing on another username or publishing publicly.

---

## Hardware & System Snapshot

| Component | Spec / State |
| :--- | :--- |
| **Laptop** | Walton Tamarind EX7 Pro (`i7-10510U`, 4C/8T) |
| **GPU** | Intel UHD Comet Lake GT2 (`i915`, `iHD` VA-API H.264/HEVC/VP9 decode) |
| **RAM / Storage** | 16 GB class · 512 GB SATA SSD (`ext4`, `fstrim.timer` active) |
| **Displays** | Dual `1920×1080 @ 60 Hz` (`HDMI-2` primary + `eDP-1`, user-managed scaling) |
| **OS / Session** | Ubuntu `26.04.1 LTS` · Kernel `7.0.0-56-generic` · GNOME Shell `50.1` (Wayland) |
| **Performance** | `0.30%` 120s idle CPU · `22.367s` boot · `0` failed systemd/user units |
| **Security** | UFW active · AppArmor `242` loaded / `161` enforcing · GDS/MMIO/Secure Boot documented |

---

## Repository Structure

```text
Ubuntu-Setup/
├── README.md                  # Project overview & GitHub entry point
├── .gitignore                 # Excludes backups/, logs/, archives, secrets & build artifacts
├── MASTER_PLAN.md             # Master roadmap & phase policy
├── PROJECT_REQUIREMENTS.md    # Authoritative user requirements & constraints
├── DESIGN_SYSTEM.md           # Graphite Focus + Blue Glass visual specification
├── DESKTOP_DESIGN.md          # Dock, panel, window & typography design details
├── APPLICATIONS.md            # Application inventory & packaging policy
├── OPTIMIZATION.md            # Hardware, graphics, battery & boot notes
├── SECURITY.md                # Security baseline & findings
├── DEVELOPMENT.md             # Development stack & on-demand policy
├── AI_WORKFLOW.md             # AI-assisted developer workflow
├── SYSTEM_REPORT.md           # Initial read-only system audit (Phase 01)
├── HARDWARE_REPORT.md         # Detailed hardware & EDID breakdown
├── TASKS.md                   # Complete phase-by-phase checklist
├── CHANGELOG.md               # Versioned change history (through 0.27.0)
├── ROLLBACK.md                # Recovery & rollback overview
├── assets/
│   └── icons/                 # Custom SVG assets (e.g., latest Facebook #0866FF icon)
├── configs/
│   ├── ai-workspace/          # 15 reusable AI prompts
│   ├── git/                   # global gitignore & project gitignore templates
│   ├── latex/                 # Zero-clutter latexmkrc (redirects aux files to /tmp)
│   ├── obsidian-vault/        # Obsidian vault Home.md & 10 Markdown templates
│   ├── ptyxis/                # Graphite color palette for Ptyxis
│   ├── starship/              # Minimal Starship prompt config
│   ├── window-controls/       # Historical CSS (removed from live system in Phase 19A.4)
│   └── zsh/                   # Modular hellskitchen.zsh config
├── docs/
│   ├── HELLSKITCHEN_COMPLETE_REPORT.md  # Full bullet-point final report (Phases 01–22)
│   ├── SCRIPTS_INDEX.md       # Complete index of all phase & utility scripts
│   └── ...                    # Phase implementation logs & user guides
├── recovery/
│   ├── setup.sh               # Interactive portable restore runner
│   ├── modules/               # desktop, terminal, applications, input, restore-config
│   ├── manifests/             # applications.json, modules.json, exclusions.txt
│   ├── tests/                 # Isolated sandbox recovery test suite
│   └── START-HERE.md          # Fresh-install quick start
├── scripts/                   # Idempotent apply, verify & rollback scripts (08 → 22 + wifi)
├── templates/                 # Reusable C, C++, CP, JS, TS, Node & Python project templates
├── wallpapers/                # Optional static dark wallpaper drop-in folder
├── backups/                   # [GITIGNORED] Local timestamped backups & portable archives
└── logs/                      # [GITIGNORED] Local diagnostic logs
```

---

## Quick Documentation Links

- **Final Full Report:** [docs/HELLSKITCHEN_COMPLETE_REPORT.md](docs/HELLSKITCHEN_COMPLETE_REPORT.md)
- **Scripts Index (all phases + superseded list):** [docs/SCRIPTS_INDEX.md](docs/SCRIPTS_INDEX.md)
- **Task Checklist:** [TASKS.md](TASKS.md) · **Changelog:** [CHANGELOG.md](CHANGELOG.md)
- **Fresh Install & Recovery:** [recovery/START-HERE.md](recovery/START-HERE.md) · [docs/BACKUP_GUIDE.md](docs/BACKUP_GUIDE.md) · [docs/FRESH_INSTALL_GUIDE.md](docs/FRESH_INSTALL_GUIDE.md)
- **Key Guides:** [docs/KEYBOARD_SHORTCUTS.md](docs/KEYBOARD_SHORTCUTS.md) · [docs/TERMINAL_GUIDE.md](docs/TERMINAL_GUIDE.md) · [docs/BANGLA_TYPING_GUIDE.md](docs/BANGLA_TYPING_GUIDE.md) · [docs/PHASE_18B_HARDENING.md](docs/PHASE_18B_HARDENING.md) · [docs/ANTIGRAVITY_IDE_REPAIR.md](docs/ANTIGRAVITY_IDE_REPAIR.md)

---

## Common Usage

Most scripts default to safe **read-only / dry-run** mode and require explicit `--apply`:

```bash
# Preview and apply the latest Facebook #0866FF circular icon
./scripts/19b-social-webapps.sh --dry-run --facebook
./scripts/19b-social-webapps.sh --apply --facebook

# Apply / verify Wi-Fi power-save optimization
./scripts/wifi-optimize.sh --verify

# Apply / verify zero-clutter LaTeX config (for Antigravity IDE)
./scripts/22-latex-clean-setup.sh --verify

# Create & verify a fresh self-contained portable backup
./scripts/20-backup.sh --apply
./scripts/20-backup-verify.sh
```

> **Important APT Warning:** Never run `sudo apt autoremove` blindly on this setup — `libflashrom1`, `libftdi1-2`, and `libjcat1` are reverse-dependencies of `fwupd` / `libfwupd3`.

---

## Key Milestones

- **Phase 08–10:** Desktop transformation (`PASS=35`), visual assets & Blur My Shell (`PASS=27`), keyboard productivity (`PASS=17`)
- **Phase 11–12:** Ptyxis/Zsh/Starship terminal (`PASS=22`), Git & GitHub CLI (`PASS=44`)
- **Phase 13:** Deferred — on-demand installation policy
- **Phase 14–16:** AI apps & Obscura (`PASS=25`), daily apps (`PASS=9`), Bangla `ibus-avro` (`PASS=13`)
- **Phase 17–18B:** Performance audit/verify (`PASS=14`, `0.30%` idle CPU), UFW hardening (`PASS=6`)
- **Phase 19A–19H:** Antigravity IDE AppArmor sandbox repair (`PASS=18`), native Brave PWAs (`PASS=10`), Nautilus bookmarks (`PASS=22`), Touchpad (`PASS=10`), Clipboard History
- **Phase 20–22:** Portable recovery toolkit (isolated test `PASS=13 FAIL=0`), WhiteSur Option A, Wi-Fi fix (`84.40 / 60.14 Mbps`), Zero-clutter LaTeX (`texlive-full` + Antigravity IDE)

---

## HellsKitchen OS 2.0 — Liquid Glass Edition *(Branch: `feat/hellskitchen-os-2.0`)*

A modular, user-level **Liquid Glass** upgrade built natively on **Ubuntu 26.04.1 LTS / GNOME Shell 50.1 (Wayland)** using existing `blur-my-shell@aunetx` v81, keeping every existing HellsKitchen feature, shortcut, monitor refresh rate (`100 Hz` + `60 Hz`), and security policy intact.

- **Dual Themes:** *Obsidian Glass* (Dark) & *Frosted Pearl* (Light) with original procedural 4K wallpapers (`v2/wallpapers/`), right-side `:minimize,maximize,close`, solid opaque app/coding interiors.
- **Zero-Daemon Utilities:** `hk-theme [dark|light|toggle|status]` and `hk-mode [premium|balanced|performance|status|restore]` (`balanced` default).
- **Safe Lifecycle:** Dry-run by default (`./v2/scripts/install.sh --dry-run`), verified SHA-256 backups (`./v2/scripts/backup.sh`), scoped & TTY-safe rollback (`./v2/scripts/rollback.sh --scoped`).
- **Docs & Attribution:** [docs/HELLSKITCHEN_2_MIGRATION.md](docs/HELLSKITCHEN_2_MIGRATION.md) · [docs/PERFORMANCE_REPORT_2_0.md](docs/PERFORMANCE_REPORT_2_0.md) · [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) *(visual inspiration from [GleamOS](https://github.com/Spidermonkey1234/gleam-os), MIT License)*.

---

## License / Usage

Personal workstation configuration repository. Review scripts, paths (`/home/mahdi`), and dry-run previews before executing anything on another machine.
