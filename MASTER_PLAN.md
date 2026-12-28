# Master Implementation Plan — HellsKitchen OS *(Updated Authoritative Roadmap)*

> **Updated:** 2026-12-26  
> **Direction:** Modern **macOS-inspired Space Grey / Graphite + Soft Blue** AI developer workstation for a **Computer Science student** on **Ubuntu 26.04.1 LTS / GNOME Shell 50.1 (Wayland)**.  
> **Audio Status:** **CANCELLED & REMOVED** — built-in speakers work and external USB sound card is used intentionally. Zero audio changes planned.  
> **Phase 13 Status (2026-12-26):** **`DEFERRED — ON-DEMAND INSTALLATION`** — all development technologies (languages, runtimes, frameworks, package managers, databases, containers, and dev apps) are now installed **strictly on demand** when required by a specific project. Existing Phase 13 scripts (`scripts/13-dev-*.sh`, `scripts/new-project.sh`), templates (`templates/`), and docs remain preserved for future use.  
> **See also:** [PROJECT_REQUIREMENTS.md](file:///home/mahdi/Ubuntu-Setup/PROJECT_REQUIREMENTS.md), [DESKTOP_DESIGN.md](file:///home/mahdi/Ubuntu-Setup/DESKTOP_DESIGN.md), [DEVELOPMENT.md](file:///home/mahdi/Ubuntu-Setup/DEVELOPMENT.md), [AI_WORKFLOW.md](file:///home/mahdi/Ubuntu-Setup/AI_WORKFLOW.md).

---

## Roadmap Overview

```mermaid
flowchart LR
    P1["Phase 01<br/>System Audit ✅"] --> P2["Phase 02<br/>Backup & Snapshot ⏳"]
    P2 --> P3["Phase 03<br/>Intel VA-API & Sec Check ⏳"]
    P3 --> P4["Phase 04<br/>Security & Fonts"]
    P4 --> P5["Phase 05<br/>macOS-Style Desktop"]
    P5 --> P6["Phase 06<br/>Ptyxis + Zsh Terminal"]
    P6 --> P7["Phase 07<br/>Core Dev + AI Workflow"]
    P7 --> P8["Phase 08<br/>Measured Optimization"]
    P8 --> P9["Phase 09<br/>Automation & Final Audit"]
```

---

## Phase 01 — Comprehensive System Audit ✅ *(Completed)*
- Read-only inspection of hardware, OS, kernel, GNOME 50.1, Wayland, dual 1080p EDID monitors, battery (`70.02%`), boot (`22.367s`), security, and packages.
- Historical reports preserved: `SYSTEM_REPORT.md`, `HARDWARE_REPORT.md`, `docs/AUDIO_REPORT.md` *(no further action)*.

## Phase 02 — Complete Backups & Timeshift Baseline Snapshot ⏳ *(In Progress — Pending Host Run)*
- **Completed:** `backups/baseline-20261226-213620/` (`14/14` SHA-256 OK); `capture-user-dconf.sh` audited safe; `timeshift 25.12.4-1` APT simulation verified (`0` removals, `431G` free on `ext4` `/dev/sda2`).
- **Pending Host Commands:** Run `capture-user-dconf.sh`, install `timeshift`, configure `RSYNC` mode (excluding `/home`, `/swap.img`, `/tmp`, APT cache; no auto schedule yet), create snapshot **`HellsKitchen-Clean-Baseline`**, verify via `sudo timeshift --list`.
- **Gate:** Do **not** change drivers or desktop appearance until snapshot is verified.

## Phase 03 — Intel Graphics Acceleration & Read-Only Security Verification ⏳ *(Pending Phase 02)*
- **Completed:** `intel-media-va-driver-non-free`, `vainfo`, `mesa-utils`, `vulkan-tools` APT simulation verified (`0` removals, official `resolute` repos); `/usr/sbin/aa-status` confirmed already installed; GDS `Vulnerable` & `intel-microcode 3.20260210.1ubuntu2` verified.
- **Pending Host Commands:** Install `intel-media-va-driver-non-free vainfo mesa-utils vulkan-tools`; verify `vainfo` (Intel `iHD` + H.264/HEVC/VP9), `glxinfo -B`, `vulkaninfo --summary`; run read-only `sudo ufw status verbose`, `sudo /usr/sbin/aa-status`, `sudo ss -tulpn`, `apt-cache policy intel-microcode`.
- **Audio:** **Explicitly skipped** (preserve working audio untouched).
- **Rollback:** `sudo apt purge -y intel-media-va-driver-non-free vainfo mesa-utils vulkan-tools`.

## Phase 04 — Security Approval & Typography Foundation
- **Objective:** Apply user-approved firewall hardening (`ufw default deny incoming`, `allow outgoing`, `enable`) and install crisp `Inter` + `JetBrains Mono` / `JetBrainsMono Nerd Font` typography (+ optional Bangla `ibus-m17n` if needed).
- **Packages:** `fonts-inter` (`4.1+ds-1`), `fonts-jetbrains-mono` (`2.304+ds-6`) + Nerd Font in `~/.local/share/fonts`.
- **Compatibility:** Official Ubuntu `resolute` repos; preserves AppArmor, unattended upgrades, `intel-microcode`, Secure Boot, and CPU mitigations.
- **Risk / Rollback:** Low risk; `sudo ufw disable` reverts firewall; removing font dir + `fc-cache -f` reverts fonts.

## Phase 05 — macOS-Inspired Desktop Transformation *(Space Grey / Graphite + Soft Blue)*
- **Objective:** Apply [DESKTOP_DESIGN.md](file:///home/mahdi/Ubuntu-Setup/DESKTOP_DESIGN.md) cleanly using **native GNOME 50.1 features first**.
- **Reuse:** Existing `ubuntu-dock@ubuntu.com` (bottom-centered floating pill, intellihide), `tiling-assistant@ubuntu.com`, `ubuntu-appindicators@ubuntu.com`, native Spotlight-like Overview search, Mission Control overview, and Wayland touchpad gestures.
- **Native Tweaks:** Left-side window controls (`close,minimize,maximize:`), hide desktop icons (`ding` disabled optionally), `Inter 10.5pt` UI font, battery %, clean dark Space Grey wallpaper, minimal modern cursor (`Bibata`), consistent dark icons (`WhiteSur`/`Papirus-Dark`).
- **Extensions (STRICT GNOME 50 check first!):** Evaluate only `Blur my Shell` (top bar + dock + overview **only**), `Just Perfection`, `User Themes` (if needed), `Clipboard Indicator`. Zero duplicate docks/tilers/monitoring widgets.
- **Test / Rollback:** Enable one by one; test dual 1080p, suspend/resume, JS logs. Rollback via `dconf load` from Phase 02 user backup or `gsettings set org.gnome.shell disable-user-extensions true`.

## Phase 06 — Lightweight Developer Terminal (`Ptyxis` + `Zsh` + `Starship`)
- **Objective:** Configure existing `Ptyxis 50.1` with Space Grey translucent theme (`90–94%`, no heavy blur), `JetBrainsMono Nerd Font`, `zsh`, `starship`, `zoxide`, `fzf`, `ripgrep`, `bat`, `btop`.
- **Performance Target:** Shell startup `< 100 ms`; zero bloated plugin frameworks.
- **Rollback:** `chsh -s /bin/bash`; restore original `~/.bashrc`.

## Phase 07 — Modular Core Dev Stack & AI-First Workflow
- **Already Installed (skip!):** `git 2.53`, `gcc`/`g++ 15.2`, `gdb 17.1`, `make 4.4`, `python3 3.14.4`, `antigravity-app`.
- **Core Additions:** `gh`, `python3-venv`, `python3-pip`, `uv`, `nodejs` (`22.22.1 LTS`), `npm` (`9.2.0`).
- **AI Workflow:** Antigravity primary agent + cloud AI browser workflow (see [AI_WORKFLOW.md](file:///home/mahdi/Ubuntu-Setup/AI_WORKFLOW.md)); **no Ollama/local LLMs**.
- **Deferred (On Demand Only):** Docker/Compose, PostgreSQL, MySQL, Java, Flutter, Android Studio, API/DB GUIs, ML frameworks.

## Phase 08 — Measured Performance & Battery Efficiency
- **Objective:** Measure before/after RAM, idle CPU, boot time, GPU decode CPU load, and battery draw on dual 1080p — **no speculative tweaks!**
- **Rules:** Keep `power-profiles-daemon` (no `tlp`), do **not** disable `crashkernel` or system services automatically, avoid random kernel/GRUB edits, avoid `apt autoremove` without review.

## Phase 09 — Automation Scripts, Reproducibility & Final Audit
- **Objective:** Codify approved changes into idempotent, `--dry-run`-capable scripts in `scripts/`, verify with `shellcheck`, export final backup manifests, and log v1.0 baseline.


---

## Live Phase 13 Deferral Notice (2026-12-26)
- **Phase 13 — Professional Programming Environment:** **`DEFERRED — ON-DEMAND INSTALLATION`**
- **Pending Phase 13 installations (`cmake`, `ninja-build`, `pkg-config`, `python3-venv`, `nodejs`, `npm`, `sqlite3`, `uv`):** Do **not** execute now.
- **Preserved for future on-demand use:** All scripts (`scripts/13-dev-*.sh`, `scripts/new-project.sh`), all 9 project templates + `templates/AGENTS.md`, all Phase 13 documentation, and all existing working tools (`gcc`, `g++`, `gdb`, `make`, `python3`, `git`, `gh`, `zsh`, `starship`, desktop & audio configs).


---

## Reconciled Live Progress Snapshot (2026-12-26)

| Phase / Item | Authoritative Status |
| :--- | :--- |
| **Phase 01 — System Audit** | ✅ Complete (historical reports preserved) |
| **Baseline Backup (`baseline-20261226-213620`)** | ✅ Verified (`14/14` SHA-256 OK) |
| **User-Session Backup (`user-session-20261226-220719`)** | ✅ Verified (`17/17` SHA-256 OK) |
| **Timeshift Snapshot** | ✅ Verified (`2026-12-26_22-07-48`, `HellsKitchen-Pre-Customization`, `RSYNC`) |
| **Intel Graphics Acceleration** | ✅ Verified (`iHD`, OpenGL, Vulkan, H.264/HEVC/VP9 decode) |
| **Audio Troubleshooting** | 🚫 Cancelled (built-in speakers work; USB sound card preserved) |
| **Phase 08 — Native Desktop Transformation** | ✅ Host Passed (`PASS: 35 / FAIL: 0 / WARN: 0`) |
| **Phase 09 — Visual Assets & Static Glass** | ✅ Host Passed (`PASS: 27 / FAIL: 0 / WARN: 0`, Blur My Shell v81, `0` JS errors) |
| **Phase 10 — Keyboard Productivity & Search** | ✅ Host Passed (`PASS: 17 / FAIL: 0 / WARN: 1`, `Super+Q` skipped, `Alt+F4` kept) |
| **Phase 11 — Developer Terminal (`Ptyxis` + `Zsh` + `Starship`)** | ✅ Host Passed (`PASS: 22 / FAIL: 0 / WARN: 0`, Bash kept as `$SHELL`) |
| **Phase 12 — Git & GitHub Setup** | ✅ Host Passed (`PASS: 44 / FAIL: 0 / WARN: 0`, GitHub HTTPS keyring auth complete) |
| **Phase 13 — Programming Environment** | ⏸️ **`DEFERRED — ON-DEMAND INSTALLATION`** (scripts & templates preserved) |
| **Phase 14 — Essential AI Apps & Obscura** | 🛠️ **Scripts & Docs Ready** (`11` scripts, `15` prompts, pending host installs) |
| **Unresolved Security Findings** | ⏳ **Pending:** UFW (`ENABLED=no` in baseline config), Secure Boot (`Setup Mode`), CPU GDS (`Vulnerable`) |


---

## Phase 15 — Essential Daily Applications (2026-12-27)
- **Status:** 🛠️ **Scripts, Vault Templates & Docs Ready** (`12` scripts, `11` vault Markdown files, `6` docs; zero installs performed in sandbox).
- **Verified Official APT:** `vlc 3.0.23-1` (`62` pkgs, `0` remv), `gnome-sushi 50.0-0ubuntu0.1` (`14` pkgs, `0` remv). `telegram-desktop` absent from Ubuntu 26.04 APT (official tarball used).
- **Extension Verified:** Clipboard Indicator (`#779`, v71+ supports GNOME 50).
- **Conflict Caught:** `Super+V` reserved by `toggle-message-tray` → skipped safely; recommend `Super+Shift+V`.


---

## Phase 17B Verified & Phase 16 Prepared (2026-12-27)
- **Phase 17B Host Verified:** `PASS=14 FAIL=0 WARN=0` · Idle CPU **`0.30%`** (120s) · GNOME Shell `0.05%` · AI bg `0.02%` · `11,570.2 MiB` avail · `47°C → 36°C` · PSI `0.00`. Zero tweaks needed!
- **Phase 16 — Minimal Bangla Support:** Scripts & docs ready (`ibus-avro 1.2+git20230914-3`, `7.8 MB`, `0` removals; **`Noto Sans Bengali` + `Noto Serif Bengali` Regular & Bold already installed!**). Pending host install & logout/login GUI check.
- **Still Deferred:** Phase 13 (on-demand dev), Clipboard Indicator.
- **Unresolved Security Note:** Intel GDS (`06-8e-0c`, `0x100`).


---

## Authoritative Pre-Phase-20 Status (Phase 19E — 2026-12-27)

See [FINAL_CONFIGURATION.md](file:///home/mahdi/Ubuntu-Setup/docs/FINAL_CONFIGURATION.md), [FINAL_SYSTEM_AUDIT.md](file:///home/mahdi/Ubuntu-Setup/docs/FINAL_SYSTEM_AUDIT.md), [CLEANUP_RECOMMENDATIONS.md](file:///home/mahdi/Ubuntu-Setup/docs/CLEANUP_RECOMMENDATIONS.md), and [PHASE_20_READINESS.md](file:///home/mahdi/Ubuntu-Setup/docs/PHASE_20_READINESS.md).

- **Completed & Host-Verified:** Phases 01, 08, 09, 10, 11, 12, 14, 15, 16, 17A/17B, 18/18B, **19A.4** (`PASS=18`, `/opt/antigravity-ide` + AppArmor `userns` + `chrome-sandbox 0755`, native right-side `:minimize,maximize,close`, traffic-light CSS removed), **19B.2** (`PASS=10`, native Brave PWAs), **19C** (`PASS=22`, 10 Nautilus bookmarks, list-view preserved), **19D** (`PASS=10`, `FTCS1000` touchpad `fingers`/`adaptive`/`natural-scroll`/DWT, mouse preserved).
- **Superseded (do NOT reapply):** Catppuccin Mocha, left-side window buttons, traffic-light GTK CSS, mandatory `125%` laptop scaling check, `focus-or-appspread`, `center-new-windows=true`, `~/.local/opt/antigravity-ide`.
- **Deferred / Cancelled:** Phase 13 (on-demand), Clipboard Indicator, Audio troubleshooting (cancelled).
- **Unresolved Security:** Intel GDS (`06-8e-0c`, `0x100`), MMIO SMT exposure, Secure Boot (`Setup Mode`).
- **Next Gate:** Run `scripts/19-final-audit.sh` on host + review cleanup decisions → approve **Phase 20 (Final Backup & Recovery Automation)**.


---

## Phase 20A — Portable Backup, Recovery & Reinstallation Automation (2026-12-27)
- **Phase 19E Host Audit Recorded:** `410 GiB` free, `8.7 GiB` avail RAM, `152 KiB` swap, PSI `0.00`/`0.00`, boot `22.367s`, `0` failed units, autostart empty, UFW enabled, SSD TRIM enabled, `74` manual APT / `1754` dpkg, `10` Nautilus bookmarks. Old `~/.local/opt/antigravity-ide` (`623 MB`, zero active refs) **preserved until backup verification**.
- **Delivered:** `recovery/` (`setup.sh`, 5 modular allowlisted scripts, `manifests/`, `tests/test-recovery.sh`), `scripts/20-{backup,backup-verify,recovery-audit}.sh`, and 6 recovery/maintenance docs (`BACKUP_GUIDE.md`, `FRESH_INSTALL_GUIDE.md`, `DISASTER_RECOVERY.md`, `PRIVATE_DATA_BACKUP.md`, `EXTERNAL_BACKUP_GUIDE.md`, `MAINTENANCE_GUIDE.md`).
- **Next Gate:** Run host audit → backup preview → portable backup creation → integrity verification → Timeshift `HellsKitchen-Final-Stable` → external backup copy. Zero live changes or final archives created in sandbox.
