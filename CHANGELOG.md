# Changelog — HellsKitchen OS

All notable changes, audits, and system modifications are documented here following [Keep a Changelog](https://keepachangelog.com/).

---

## [0.1.0] — 2026-12-26 (Phase 01: Comprehensive System Audit)

### Added
- Completed read-only, non-privileged hardware, OS, desktop, driver, power, boot, security, and package audit of the Walton Tamarind EX7 Pro running Ubuntu 26.04.1 LTS (Resolute Raccoon) / Linux `7.0.0-56-generic` / GNOME Shell `50.1` (Wayland).
- Created full project documentation suite in `/home/mahdi/Ubuntu-Setup`:
  - `README.md`
  - `SYSTEM_REPORT.md`
  - `HARDWARE_REPORT.md`
  - `MASTER_PLAN.md`
  - `DESIGN_SYSTEM.md`
  - `APPLICATIONS.md`
  - `OPTIMIZATION.md`
  - `SECURITY.md`
  - `TASKS.md`
  - `CHANGELOG.md`
  - `ROLLBACK.md`

### Key Findings Recorded
- Verified dual 1080p60 display setup (`eDP-1` CMN + `HDMI-A-2` HCS `WDF13C22I`).
- Identified battery wear (`70.02%` health: `25.34 Wh` / `36.20 Wh`) and lack of EC charge threshold support.
- Identified missing Intel VA-API media driver (`intel-media-va-driver-non-free`).
- Identified missing internal analog audio codec on `card0` (HDMI only; currently using C-Media USB audio).
- Identified `SecureBoot disabled` (Setup Mode) and UFW configured `ENABLED=no`.
- Identified `crashkernel` reserving `512 MB` RAM and boot time `22.367s` (`plymouth-quit-wait` `7.185s`, `NetworkManager-wait-online` `5.846s`).
- Verified `0` failed systemd system and user units.

### System Changes
- **None.** Zero packages installed/removed, zero system settings modified, zero `sudo` commands executed.


---

## [0.1.1] — 2026-12-26 (Recovery Preparation & Hardware Verification)

### Added
- Created verified timestamped backup `/home/mahdi/Ubuntu-Setup/backups/baseline-20261226-213620/` containing sandbox-accessible package manifests (`46` manual APT, `1,618` total dpkg, `13` snap filenames, `7` system GNOME extensions, `1` Wayland session), APT sources, baseline `ufw.conf`, `20auto-upgrades`, `alsa-base.conf`, restoration guide, manifest, `SHA256SUMS` (`14/14 OK`), and read-only host helper `capture-user-dconf.sh`.
- Created 6 new documentation reports inside `docs/`:
  - `docs/BASELINE_BACKUP.md`
  - `docs/RECOVERY_PLAN.md`
  - `docs/GRAPHICS_REPORT.md`
  - `docs/AUDIO_REPORT.md`
  - `docs/SECURITY_REPORT.md`
  - `docs/PHASE_06_SUMMARY.md`

### Key Verification Results
- **Timeshift:** `25.12.4-1` available in `resolute/universe` (not installed); `RSYNC` mode planned for `ext4` root.
- **Graphics:** `i915`, `/dev/dri/renderD128`, Mesa `26.2.4`, `mesa-vulkan-drivers`, and `libva2` verified installed; **`intel-media-va-driver-non-free` (`26.1.2+ds1-1`) missing** (and conflicts with `intel-media-va-driver`).
- **Audio:** Confirmed `hdaudioC0D0` (analog codec) absent on `00:1f.3`; only `hdaudioC0D2` (`Intel Kabylake HDMI`) enumerates. Ruled out missing SOF firmware, missing UCM2, and `modprobe.d` blacklists. Requires host `dmesg` + BIOS check.
- **Security:** `gather_data_sampling: Vulnerable` confirmed; `intel-microcode` `3.20260210.1ubuntu2` (active rev `0x100`) matches latest local APT candidate; UFW `ENABLED=no`; unattended upgrades enabled and healthy.

### System Changes
- **None.** Strictly sandboxed read-only diagnostics + workspace backup files only. Zero `sudo`, zero package changes, zero system configuration changes.


---

## [0.2.0] — 2026-12-26 (Authoritative Direction Pivot: macOS-Inspired AI Developer Workstation)

### Changed
- **Project Direction Updated (Authoritative):** Pivoted from Catppuccin Mocha to a **modern macOS-inspired minimalist dark interface** (**Space Grey / Graphite + Soft Blue `#64a8ff`**), optimized for a **Computer Science student & AI-first developer** (Antigravity + cloud AI, dual 1080p60 monitors).
- Updated `MASTER_PLAN.md`, `DESIGN_SYSTEM.md`, `APPLICATIONS.md`, `OPTIMIZATION.md`, `ROLLBACK.md`, and `TASKS.md` to reflect the new requirements, priorities, modular dev stack, and measured-only optimization discipline.

### Added
- Created `PROJECT_REQUIREMENTS.md`, `AI_WORKFLOW.md`, `DEVELOPMENT.md`, `DESKTOP_DESIGN.md`, and `docs/PHASE_07_FINAL_SUMMARY.md`.
- Verified `gdb 17.1-2ubuntu1` is already installed (will not reinstall).
- Verified official Ubuntu `26.04` (`resolute`) APT availability for `gh`, `zsh`, `starship`, `zoxide`, `fzf`, `ripgrep`, `bat`, `btop`, `python3-venv`, `python3-pip`, `nodejs` (`22.22.1 LTS`), `npm`, `fonts-inter`, and `fonts-jetbrains-mono`.
- Verified APT dry-run simulations (`0` removals) for `timeshift` (`25.12.4-1`) and GPU stack (`intel-media-va-driver-non-free`, `vainfo`, `mesa-utils`, `vulkan-tools`).
- Verified `/usr/sbin/aa-status` is already present.

### Removed / Cancelled
- **Audio troubleshooting CANCELLED** and removed from all pending roadmap phases (user confirmed built-in speakers work and external USB sound card is used intentionally). Historical `docs/AUDIO_REPORT.md` preserved untouched; zero audio modifications will be made.
- Explicitly excluded Ollama/local LLMs, extra desktop environments, live wallpapers, excessive blur, `tlp`, duplicate apps/extensions, and automatic `apt autoremove`.

### System Changes
- **None.** All work remained strictly read-only inside the sandbox; host execution of user-session backup, Timeshift snapshot, VA-API install, and live security checks remain pending user terminal execution/approval.


---

## [0.2.1] — 2026-12-26 (Final Design Locked: HYBRID — GRAPHITE FOCUS + BLUE GLASS)

### Changed
- Updated `DESIGN_SYSTEM.md` and `DESKTOP_DESIGN.md` with the confirmed final specification: **HYBRID — GRAPHITE FOCUS + BLUE GLASS** (`#111113` primary, `#1C1C1E` opaque app/terminal, `#2C2C2E` secondary, `#64A8FF` accent, `#F5F5F7` primary text, `#A1A1AA` secondary text; blur strictly restricted to dock and top panel).
- Added a full Essential vs Optional package/extension breakdown and Stage 1–3 desktop transformation checklist with exact fast rollback commands.

### Verified Progress
- Verified newly completed host backup `backups/user-session-20261226-220719/` (`17/17` SHA-256 OK).
- Confirmed host installations: `timeshift 25.12.4-1`, `intel-media-va-driver-non-free 26.1.2+ds1-1`, `vainfo 2.22.0+ds1-2build1`, `mesa-utils 9.0.0-2build1`, `vulkan-tools 1.4.341.0+dfsg1-1`.
- Verified official Ubuntu `resolute` APT availability for `gnome-shell-extension-user-theme 50.0-1` (explicit GNOME 50 match), `gnome-tweaks 49.0-1`, `gnome-shell-extension-manager 0.6.5-1`, `papirus-icon-theme`, and `bibata-cursor-theme`.

### System Changes
- **None in this planning step.** Zero packages installed, zero visual changes executed, existing audio strictly preserved.


---

## [0.3.0] — 2026-12-26 (Phase 08: Native Desktop Transformation Scripts Built)

### Recorded Host Milestones
- Verified baseline backup `backups/baseline-20261226-213620/` (`14/14` OK) and user-session backup `backups/user-session-20261226-220719/` (`17/17` OK).
- Recorded Timeshift RSYNC snapshot `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`, Status OK).
- Recorded verified Intel UHD Graphics acceleration (`iHD`, OpenGL, Vulkan, H.264/HEVC/VP9 hardware decoding).

### Added
- `scripts/08-desktop-native.sh` — idempotent, non-root, schema-checked native GNOME 50 configurator for **HYBRID — GRAPHITE FOCUS + BLUE GLASS** (records `UNSET` vs `EXPLICIT` state before changes, supports `--dry-run`).
- `scripts/08-desktop-rollback.sh` — targeted rollback restoring only keys modified by Phase 08 (+ original `ding` state).
- `scripts/08-desktop-verify.sh` — read-only verifier for font packages, `fc-match`, GSettings targets, `ding`, `favorite-apps`, and `monitors.xml`.
- `docs/PHASE_08_IMPLEMENTATION.md` — full before/after table, host commands, deferred extension features, and rollback guide.

### Verification
- `bash -n` passed on all 3 scripts; `--dry-run` confirmed `0` unsupported/warned keys across all 37 target GNOME 50.1 keys.
- `apt-get -s install fonts-inter fonts-jetbrains-mono`: `0` upgraded, `2` newly installed, `0` to remove.

### Pending Host Execution
- Live font installation and script execution inside the active GNOME Wayland session remain pending host terminal run (zero sandbox bypasses performed).


---

## [0.4.0] — 2026-12-26 (Phase 09: Visual Assets & Static Glass Scripts Built)

### Recorded Host Milestone
- Phase 08 verified complete (`PASS: 35 / FAIL: 0 / WARN: 0`; 21 changes applied, 17 already compliant).
- Approved Graphite Blue wallpaper applied manually and marked preserved.

### Added
- `scripts/09-visual-assets.sh` — separated, idempotent setup for `Papirus-Dark`, `Bibata-Modern-Ice` (`24px`), and refined `ubuntu-dock` (`42px`, `force-straight-corner=false`, `0.64` opacity, `#1c2434` tint, `#64a8ff` dot, border-width `0`).
- `scripts/09-glass-effects.sh` — separated static-blur configurator for `blur-my-shell@aunetx` (verifies `shell-version` `50` in `metadata.json`, logs pre-blur RSS/RAM/thermals baseline, enables **panel + dock static blur ONLY**, disables all other blur targets).
- `scripts/09-visual-verify.sh` and `scripts/09-visual-rollback.sh` (`--assets` / `--glass` / `--all`).
- `docs/PHASE_09_IMPLEMENTATION.md` — full compatibility notes, unsupported dock keys, performance rationale, host commands, and rollback guide.

### Verification
- `apt-get -s install papirus-icon-theme bibata-cursor-theme`: `0` upgraded, `2` newly installed, `0` to remove (official `resolute`).
- `bash -n` passed on all 4 scripts; `09-visual-assets.sh --dry-run`: `Unsupported=0`.
- `Blur my Shell` (`#3193`, v76–81+) verified compatible with GNOME Shell `50`.

### Pending Host Execution
- Package install, user extension install (`Blur my Shell`), and live execution of Phase 09 scripts remain pending host terminal run (zero sandbox bypasses performed).


---

## [0.5.0] — 2026-12-26 (Phase 10: Keyboard Productivity & Search Scripts Built)

### Recorded Host Milestone
- Phase 09 verified complete (`PASS: 27 / FAIL: 0 / WARN: 0`, Blur My Shell v81 enabled, static panel + dock blur ON, app blur OFF, `gnome-shell` RSS `361,528 KB`, `0` JS/blur errors).

### Added
- `scripts/10-productivity.sh` — non-root, idempotent shortcut configurator with token-exact live conflict scanning across all GNOME schemas, Ubuntu Dock, Tiling Assistant, and existing custom keybindings; preserves all alternates and records `UNSET`/`EXPLICIT` rollback state.
- `scripts/10-productivity-verify.sh` & `scripts/10-productivity-rollback.sh`.
- `docs/KEYBOARD_SHORTCUTS.md` & `docs/PHASE_10_IMPLEMENTATION.md`.

### Findings
- Verified exact `.desktop` launch commands (`ptyxis`, `nautilus`, `/snap/bin/firefox`, `/opt/Antigravity/antigravity-app`).
- Detected real conflict on `Super+Q` (`dash-to-dock.shortcut = '<Super>q'`) — safely skipped with recommendations (`Alt+F4` default or `Super+Shift+Q`).
- Native GNOME Overview Search & dual-monitor shortcuts preserved untouched; zero software or extensions installed.

### Pending Host Execution
- Live execution of `scripts/10-productivity.sh` and `scripts/10-productivity-verify.sh` inside the active GNOME Wayland session.


---

## [0.6.0] — 2026-12-26 (Phase 11: Professional Developer Terminal Built)

### Recorded Host Milestone
- Phase 10 verified complete (`PASS: 17 / FAIL: 0 / WARN: 1`; `Super+Q` intentionally skipped, `Alt+F4` preserved).

### Added
- Modular configs:
  - `configs/zsh/hellskitchen.zsh` (history hygiene, cached case-insensitive completion, safe aliases incl. `batcat` fallback, `zoxide`, `fzf`, `starship`, `zsh-autosuggestions`, `zsh-syntax-highlighting` last).
  - `configs/starship/starship.toml` (minimal two-line prompt, pure Unicode/ASCII, exact Graphite + Soft Blue palette).
  - `configs/ptyxis/hellskitchen-graphite.palette` (`#111113` bg, `#F5F5F7` fg, `#64A8FF` cursor/blue).
- Scripts: `scripts/11-terminal-install.sh`, `scripts/11-terminal-configure.sh`, `scripts/11-terminal-verify.sh`, `scripts/11-terminal-rollback.sh`.
- Docs: `docs/PHASE_11_IMPLEMENTATION.md`, `docs/TERMINAL_GUIDE.md`, `docs/TERMINAL_SHORTCUTS.md`.

### Verification
- `apt-get -s install`: `0` upgraded, `14` newly installed, `0` to remove across all 9 packages (official `resolute`).
- `bash -n` passed on all 4 scripts; `tomllib` validated `starship.toml`; dry-runs passed.
- Preserved original Ptyxis profile UUID `2449a910be28d57695fe5ff56b2fb444`, macOS-style Copy/Paste/Select-All shortcuts (`Ctrl+C`/`Ctrl+V`/`Ctrl+A`), Bash, and `$SHELL`.

### Pending Host Execution
- Package install, user-level configuration, live Ptyxis profile setup, and `bash` vs `zsh` host startup benchmark remain pending user execution.


---

## [0.7.0] — 2026-12-26 (Phase 12: Professional Git & GitHub Setup Built)

### Recorded Host Milestone
- Phase 11 verified complete (`PASS: 22 / FAIL: 0 / WARN: 0`, Zsh `5.9` `69.1 ms`, Bash `28.2 ms` kept as `$SHELL`, Starship `1.22.1`).

### Added
- `configs/git/gitignore_global` + 4 project templates (`python`, `node`, `c_cpp`, `general`) preserving `.env.example`.
- Scripts: `scripts/12-git-install.sh`, `scripts/12-git-configure.sh`, `scripts/12-git-identity.sh`, `scripts/12-git-verify.sh`, `scripts/12-git-rollback.sh` (private backups outside workspace at `~/.local/state/hellskitchen-git-backup/`, mode `700/600`).
- Docs: `docs/PHASE_12_IMPLEMENTATION.md`, `docs/GIT_GUIDE.md`, `docs/GITHUB_AUTHENTICATION.md`, `docs/GIT_CHEATSHEET.md`, `docs/AI_GIT_SAFETY.md`.

### Verification
- `apt-get -s install gh`: `0` upgraded, `1` newly installed (`2.46.0-4`), `0` to remove.
- `bash -n` passed on all 5 scripts; dry-runs clean; all 4 gitignore templates verified in isolated `/tmp` repo.
- Zero credentials exposed, zero SSH keys touched, zero auto-auth or pushes performed.


---

## [0.7.1] — 2026-12-26 (Fix: `scripts/12-git-verify.sh` Unborn `HEAD` & Masked Failure)

### Fixed
- Fixed `scripts/12-git-verify.sh` Section 4 where `git unstage app.txt` (`git restore --staged -- app.txt`) ran before an initial commit existed (`fatal: could not resolve 'HEAD'`), and where the non-`set -e` subshell masked the failure behind the final `git last` exit code.
- Now uses `git config --local` test identity, creates an initial commit before HEAD-dependent checks, verifies index staging/unstaging and working-tree content preservation, and asserts every command's exit status individually without hiding stderr.
- Updated `docs/PHASE_12_IMPLEMENTATION.md`. Tested in isolated fake `HOME` (`13/13` temp-repo checks passed, zero `fatal:` errors).


---

## [0.8.0] — 2026-12-26 (Phase 13: Professional Programming Environment Built)

### Recorded Host Milestone
- Phase 12 verified complete (`PASS: 44 / FAIL: 0 / WARN: 0`, `HEAD` check fixed, GitHub HTTPS keyring auth working).

### Added
- 9 reusable templates (`c-basic`, `cpp-basic`, `cpp-cmake`, `competitive-programming`, `python-basic`, `python-uv`, `javascript-basic`, `typescript-basic`, `node-backend`) + `templates/AGENTS.md`.
- 5 scripts: `13-dev-install.sh`, `13-dev-configure.sh`, `13-dev-verify.sh`, `13-dev-rollback.sh`, `new-project.sh`.
- 7 docs: `PHASE_13_IMPLEMENTATION.md`, `DEVELOPMENT_ENVIRONMENT.md`, `CPP_GUIDE.md`, `PYTHON_GUIDE.md`, `NODE_GUIDE.md`, `PROJECT_CREATION_GUIDE.md`, `PROGRAMMING_CHEATSHEET.md`.

### Verification
- Verified `gcc`/`g++ 15.2.0` live for C17, C++17, C++20, C++23; verified `c`, `cpp`, `cp` (ASan/UBSan), `python` unittest templates and `new-project.sh` safety guards in `/tmp`.
- APT simulation: `0 upgraded, 412 newly installed, 0 to remove` (official `resolute`; `npm` pulls small `node-*` deps). Confirmed `uv` absent in Ubuntu `26.04` APT (manual SHA-256 tarball option documented).
- Zero Docker, Java, Flutter, Android Studio, DB servers, global pip/npm, or ML libraries installed.


---

## [0.8.1] — 2026-12-26 (Direction Update: Phase 13 Deferred — On-Demand Installation)

### Changed
- Marked **Phase 13 (Professional Programming Environment)** as **`DEFERRED — ON-DEMAND INSTALLATION`**.
- Adopted an **on-demand installation strategy** for all development languages, runtimes, frameworks, package managers, databases, containers, and dev apps (install only when required by a specific project).
- Updated `MASTER_PLAN.md`, `TASKS.md`, `PROJECT_REQUIREMENTS.md`, and `CHANGELOG.md`.

### Preserved
- All existing tools, project templates, installation scripts (`scripts/13-dev-*.sh`, `scripts/new-project.sh`), documentation, Git/GitHub configuration, terminal configuration, desktop customization, and working packages remain intact and untouched.

### System Changes
- **None.** Zero packages installed or removed, zero system modifications.


---

## [0.9.0] — 2026-12-26 (Phase 14: Essential AI Apps, Obscura & Doc Reconciliation)

### Reconciled Verified Host Milestones
- Recorded completion of Phases 08 (`35/0/0`), 09 (`27/0/0`, Blur My Shell v81), 10 (`17/0/1`), 11 (`22/0/0`), 12 (`44/0/0`, GitHub HTTPS keyring auth), backups (`14/14`, `17/17`), Timeshift `2026-12-26_22-07-48`, and Intel VA-API.
- Kept Phase 13 **`DEFERRED — ON-DEMAND INSTALLATION`** and unresolved security findings pending in `TASKS.md` and `MASTER_PLAN.md`.

### Added
- 15 reusable AI prompts under `configs/ai-workspace/Prompts/` (7 categories).
- 11 modular executable scripts (`scripts/14-*.sh`) for Brave Stable (official signed DEB822), official ChatGPT Desktop `.deb`, Antigravity Standalone IDE (coexistence conflict check vs `antigravity-app 2.43.1`), Gemini Brave Web-App launcher, **Obscura headless browser** (`~/.local/bin/obscura`, SHA-256 enforced, rendering binary, no stealth/daemon), `~/AI-Workspace/`, conflict-free AI shortcuts (`Super+Shift+{C,G,I,H}`), dock organization (all-8 safety gate), verify & rollback.
- Docs: `docs/PHASE_14_IMPLEMENTATION.md`, `docs/AI_APPLICATIONS.md`, `docs/AI_PRODUCTIVITY_GUIDE.md`, `docs/AI_PROMPT_INDEX.md`, `docs/OBSCURA_GUIDE.md`, updated `AI_WORKFLOW.md`.

### Verification
- `bash -n` passed on all 11 scripts; dry-runs passed; zero shortcut conflicts detected for `Super+Shift+{C,G,I,H}`.
- Zero Phase 13 packages, Docker, Node/npm, Python packages, local LLMs, browser extensions, or unauthorized software installed.


---

## [0.10.0] — 2026-12-27 (Phase 15: Essential Daily Applications Prepared)

### Recorded Host Milestone
- Phase 14 verified complete (**`PASS: 25 / FAIL: 0 / WARN: 0`**), including Antigravity Standalone IDE launcher fix.

### Added
- Obsidian Markdown vault templates (`configs/obsidian-vault/`: `Home.md` + 10 templates, zero plugins/sync).
- 12 executable scripts (`scripts/15-*.sh`) covering audit, ONLYOFFICE, Obsidian + vault, VLC + GNOME Sushi, LocalSend, WhatsApp Brave launcher, Telegram official tarball, privacy-first Clipboard Indicator (`#779`), conflict-safe shortcuts, verify & rollback.
- 6 docs: `PHASE_15_IMPLEMENTATION.md`, `DAILY_APPLICATIONS.md`, `OBSIDIAN_GUIDE.md`, `CLIPBOARD_PRIVACY.md`, `LOCALSEND_GUIDE.md`, `DAILY_SHORTCUTS.md`.

### Verification & Findings
- Zero duplicate apps or LibreOffice installed; `Noto Sans Bengali` verified ready.
- APT sim (`vlc` + `gnome-sushi 50.0`): `0 upgraded, 76 newly installed, 0 to remove`.
- `telegram-desktop` unavailable in Ubuntu `26.04` APT (official x64 tarball used).
- `Super+V` conflict detected with `toggle-message-tray` (skipped safely; recommend `Super+Shift+V`).
- `bash -n` OK on all 12 scripts; dry-runs clean; zero Phase 13/Node/Docker/firewall/audio/dock modifications.


---

## [0.11.0] — 2026-12-27 (Phase 18: Read-Only Security & Privacy Audit)

### Recorded Host Milestone
- Phase 15 completed (**`PASS: 9 / FAIL: 0 / WARN: 1`**); Clipboard Indicator intentionally skipped (**Deferred**); Phase 13 remains **Deferred**.
- Verified installed apps & signed HTTPS APT repos: `brave-browser 1.101.68`, `chatgpt 26.1218.51550`, `antigravity-app 2.43.1`, `onlyoffice-desktopeditors 10.0.0-169`, `obsidian 1.16.2`, `localsend 1.19.1+66`, `vlc 3.0.23-1`, `gnome-sushi 50.0-0ubuntu0.1`.

### Added
- `scripts/18-security-audit.sh` — strictly read-only, redacted, non-privileged audit helper (zero auto-`sudo`, zero remote scanning, zero secrets printed).
- Docs: `docs/PHASE_18_SECURITY_AUDIT.md`, `docs/SECURITY_RECOMMENDATIONS.md`, `docs/PRIVACY_CHECKLIST.md`, `docs/APPLICATION_UPDATE_POLICY.md`.

### Key Findings
- **High:** `/etc/ufw/ufw.conf` remains `ENABLED=no`.
- **Medium:** Secure Boot disabled (Setup Mode); CPU `gather_data_sampling: Vulnerable` (active microcode `0x100`, `intel-microcode 3.20260210.1ubuntu2` latest local).
- **Low:** 6 non-APT apps require manual monthly updates (documented in `APPLICATION_UPDATE_POLICY.md`).
- **Healthy:** Kernel `7.0.0-56-generic` (`taint=0`), `0` pending APT updates, `reboot-required: NO`, `unattended-upgrades` enabled, all 3 third-party APT repos signed over HTTPS.
- **System Changes:** **None.** Zero modifications made.


---

## [0.11.1] — 2026-12-27 (Phase 18B: Minimal UFW Hardening Prep, GDS & UDP 3702 Analysis)

### Recorded Host Audit Verifications
- AppArmor loaded (`242` profiles, `161` enforcing); `~/.ssh` `700` / private key `600`; all TCP listeners loopback-only; Timeshift healthy with pre-customization snapshot.

### Identified
- **UDP `3702` Python3 listener:** Confirmed **`wsdd 2:0.8-5ubuntu1`** (legitimate Ubuntu dependency of `ubuntu-desktop-minimal` & `gvfs-backends` for LAN SMB discovery — left untouched).
- **Intel GDS (`06-8e-0c`, `0x100`):** No `mitigations=off` or `gather_data_sampling=off` flag in `/proc/cmdline`; matches cached `intel-microcode 3.20260210.1ubuntu2`. Keep automatic updates active; do not disable AVX/SMT.

### Added
- `scripts/18-firewall.sh` (read-only default; requires `--apply` + interactive `YES`, private `/root` backup, preserves routed policy, zero `--force`/`reset`/auto-opened ports).
- `scripts/18-firewall-verify.sh`, `scripts/18-firewall-rollback.sh`, `scripts/18-cpu-security-check.sh`.
- `docs/PHASE_18B_HARDENING.md` (incl. trusted-LAN-only optional LocalSend `53317` docs).

### System Changes
- **None in sandbox.** Zero privileged modifications performed.


---

## [0.12.0] — 2026-12-27 (Phase 17A: Read-Only Performance, Battery & Resource Audit)

### Recorded Security Milestone
- UFW enabled manually (`PASS=6 FAIL=0 WARN=0`): incoming `deny`, outgoing `allow`, routed disabled, logging `low`, no LocalSend exception added. Intel GDS remains unresolved. Phase 13 and Clipboard Indicator remain deferred.

### Added
- 4 read-only scripts: `scripts/17-performance-audit.sh` (PSS app grouping, CPU/thermal/PSI/boot/GNOME), `scripts/17-performance-monitor.sh` (`--idle` 60s, `--workload` 60s, `--battery` 120s, avg/peak/p95), `scripts/17-battery-audit.sh`, `scripts/17-storage-audit.sh`.
- Docs: `docs/PHASE_17A_PERFORMANCE_AUDIT.md`, `docs/PERFORMANCE_BASELINE.md`, `docs/OPTIMIZATION_RECOMMENDATIONS.md`.
- Timestamped read-only logs written under `logs/`.

### Key Measured Findings (Zero Modifications Made)
- **Zero memory pressure:** `9.3 GiB` available, `8.5 GiB` healthy page cache, `152 KiB` swap used, `oom_kill=0`, PSI `0.00`/`0.00` → **ZRAM ranked P3 (skip today)**.
- **Static blur overhead:** `+2.2 MiB` `gnome-shell` RSS (`359,276 KB` → `361,528 KB`) → **keep Blur My Shell**.
- **Battery:** `70.08%` health (`2,225 / 3,175 mAh`), no EC thresholds; keep `power-profiles-daemon` + `thermald` (skip `tlp`).
- **Storage:** `33G` used / `411G` free (`8%`), `fstrim.timer` enabled, APT `241M`, snaps `1.7G`, journal `17M`.
- **Thermals:** `x86_pkg_temp 63°C`, brief transient turbo throttle (`total_time_ms=2 ms`).


---

## [0.12.1] — 2026-12-27 (Phase 17B: Benchmark Audit & Targeted Optimization Guidance)

### Recorded Host Benchmarks
- Idle: `8.68%` CPU, `44.4°C`, `9,546 MiB` avail, `0.15 MiB` swap, `gnome-shell` RSS `393.3 MiB`.
- Workload: `9.60%` CPU (`3,227 MHz` peak), `42.5°C`, `9,589 MiB` avail.
- Battery: **`6.07 W` avg** / `8.55 W` peak (`70.08%`, `25.365 Wh`).
- Top PSS: Brave `1,599 MiB`, ChatGPT `1,445 MiB`, Antigravity App `698 MiB`, `language_server` `400 MiB`, GNOME Shell `292 MiB`, Codex `231 MiB`.

### Added
- `scripts/17-idle-diagnostics.sh` — 120s interval-based `/proc` delta CPU profiler (no guest double-count, measures own overhead, zero `ps` forks, redacted).
- `scripts/17-performance-verify.sh` — preserves all defaults & security checks (`PASS=14 FAIL=0 WARN=0` in sandbox).
- Docs: `docs/PHASE_17B_OPTIMIZATION.md`, `docs/AI_APPLICATION_OPTIMIZATION.md`, `docs/BATTERY_OPTIMIZATION.md`.

### Findings & Verdict
- Identified why idle ≈ workload: AI/browser apps remained open (`MemAvailable` within 42 MiB, `gnome-shell` RSS within 0.14 MiB). Audited `17-performance-monitor.sh` honestly (guest cols, drift, AC `0.00 W`, RSS label, missing `min`).
- Boot `22.367s` healthy (`GRUB_TIMEOUT=0`, zero network mounts). **Zero system tweaks applied** — preserved all defaults, security, audio, desktop, and deferred phases untouched.


---

## [0.13.0] — 2026-12-27 (Phase 17B Verified & Phase 16 Minimal Bangla Prepared)

### Recorded Host Milestone (Phase 17B)
- **`PASS=14 FAIL=0 WARN=0`** · Idle CPU **`0.30%`** (120s interval) · GNOME Shell `0.05%` · AI bg `0.02%` · `11,570.2 MiB` available RAM · `47°C → 36°C` · PSI `0.00`/`0.00`. Zero risky tweaks required.

### Added (Phase 16)
- 5 scripts (`scripts/16-bangla-{audit,install,configure,verify,rollback}.sh`) — dynamic Avro engine ID discovery, zero hardcoded IDs, preserves English layouts & `Super+Space`, no `fcitx5`/PPAs/remote scripts.
- 3 docs: `docs/PHASE_16_BANGLA.md`, `docs/BANGLA_TYPING_GUIDE.md`, `docs/ACADEMIC_FONT_GUIDE.md`.

### Verification
- `apt-get -s install ibus-avro`: `0 upgraded, 1 newly installed (1.2+git20230914-3, 7.8 MB), 0 to remove`.
- Verified **`Noto Sans Bengali` & `Noto Serif Bengali` (Regular + Bold)** already installed via `fonts-noto-core` (`0` extra font packages needed!).
- `bash -n` OK on all 5 scripts; dry-runs & `16-bangla-verify.sh` passed (`PASS=8 FAIL=0 WARN=2`).


---

## [0.14.0] — 2026-12-27 (Phase 16 Verified & Phase 19A Right-Side Coloured Window Controls)

### Recorded Host Milestone (Phase 16)
- **`PASS=13 FAIL=0 WARN=0`** (`ibus-avro` configured, `Noto Sans Bengali` & `Noto Serif Bengali` verified). Manual Bangla GUI typing remains unconfirmed.

### Added (Phase 19A)
- Strictly scoped user-level window-control stylesheets: `configs/window-controls/gtk3.css` (`GTK 3.24.52`) and `configs/window-controls/gtk4.css` (`GTK 4.22.4` / `Libadwaita 1.9.1`) — macOS-inspired traffic lights on the right (`:minimize,maximize,close`: `#FEBC2E`, `#28C840`, `#FF5F57`), `14px` circular dots, comfortable click targets, hover glyphs, `#48484A` backdrop dim, `#64A8FF` keyboard focus ring, zero global button/tab/dialog restyling.
- 3 non-root scripts: `scripts/19-window-controls.sh` (`--dry-run`, `--apply`, `--position-only`, `--colors-only`, `HELLSKITCHEN_BACKUP_ROOT` test hook), `scripts/19-window-controls-verify.sh`, and `scripts/19-window-controls-rollback.sh` (independent rollback, preserves post-install user CSS edits & symlinks, cleans override pointer while keeping historical `.tsv` backups).
- Documentation: `docs/PHASE_19A_WINDOW_CONTROLS.md` (15-app A/B/C/D compatibility matrix, toolkit versions, restart steps, rollback commands, manual visual checklist).

### Changed
- Updated `scripts/08-desktop-native.sh`, `scripts/08-desktop-verify.sh`, and `scripts/09-visual-verify.sh` to recognize `':minimize,maximize,close'` as the intentional Phase 19A override while preserving historical `backups/phase08-state-*.tsv` files untouched.
- Updated `TASKS.md` with Phase 16 host verification and Phase 19A status.

### Verification
- `bash -n` syntax check OK across all 6 created/edited scripts.
- Isolated fake-`HOME` test suite passed `4/4`: dry-run/CSS validation, empty-`HOME` apply + verify (`PASS=8 FAIL=0 WARN=1`) + post-edit rollback preservation, pre-existing `gtk.css` double-apply idempotency + rollback, and symlinked `gtk.css` preservation.
- **System Changes:** None in sandbox (`DBUS_SESSION_BUS_ADDRESS` unset). Pending host execution & visual confirmation.


---

## [0.15.0] — 2026-12-27 (Phase 19A Verified & Phase 19A.2 Diagnostic-First Prep)

### Recorded Host Milestone (Phase 19A)
- **`PASS=9 FAIL=0 WARN=0`** — coloured right-side window buttons confirmed working in native GTK apps; other apps retain own controls.

### Added (Phase 19A.2 — Diagnostic-First)
- 4 non-root scripts: `scripts/19-window-diagnostics.sh` (read-only live Mutter DisplayConfig, `monitors.xml` diff vs baseline, placement/focus/stacking, Dock, Tiling Assistant, Blur my Shell, shortcuts, filtered `journalctl --user` errors), `scripts/19-window-management.sh` (dry-run default, `--apply`, independent `--smart-placement` / `--dock-preview` / `--tiling-popup` flags, schema/enum/writable checks, timestamped backups), `scripts/19-window-management-verify.sh`, `scripts/19-window-management-rollback.sh`.
- 3 docs: `docs/PHASE_19A2_WINDOW_FIX.md` (evidence-based Phase 08/09/10/17/19A audit + before/after table + isolated extension tests), `docs/DISPLAY_SCALING.md` (125% `eDP-1` / 100% `HDMI-2` baseline findings & safe GNOME Settings workflow), `docs/APPLICATION_TITLEBARS.md` (11-app matrix + CSS hitbox safety analysis).

### Evidence-Based Findings (Zero Speculative Changes Made)
- Baseline `backups/user-session-20261226-220719/monitors.xml` already had `eDP-1` at `1.25` (125%) and `HDMI-2` primary at `1.0` (100%), with `experimental-features=['scale-monitor-framebuffer', 'xwayland-native-scaling']`.
- Identified 3 prime default-config causes to confirm on live host before changing: `org.gnome.mutter.center-new-windows=true` (dead-center overlap), `dash-to-dock.click-action='focus-or-appspread'` (abrupt full-screen appspread), and baseline `tiling-assistant.tiling-popup-all-workspace=true` (cross-workspace clutter).
- Verified Phase 19A GTK CSS preserves `24×24px` (GTK4) / `22×22px` (GTK3) click targets with zero drag/resize/height changes.
- **System Changes:** None. `bash -n` OK on all 4 scripts; dry-run, rollback, and `monitors.xml` XML verifier tests passed. Waiting for live `19-window-diagnostics.sh` output before applying fixes.


---

## [0.16.0] — 2026-12-27 (Phase 19A.3: Multitasking, Focus Indicator & Rendering Diagnostics)

### Analyzed Real Host Diagnostics (`logs/phase19a2-diagnostics-20261227-024229.txt`)
- Confirmed `center-new-windows=true`, `dash-to-dock.click-action='focus-or-appspread'`, `tiling-assistant.tiling-popup-all-workspace=true`, `focus-hint=0`, and live `eDP-1` currently `100%` (reverted from Dec 26 `125%` backup).
- Confirmed repeated GNOME Shell `50.1` journal errors: `needs an allocation`, `Error in size change accounting.`, and `value "inf" ... 'scale-x'/'scale-y'`.
- Verified source code: Ubuntu Dock `minimize-or-previews` (`appIcons.js:662–683`) provides exact Windows-like single-window toggle & multi-window previews (no native hover-only preview); Tiling Assistant `focus-hint=3` (`STATIC_OUTLINE` + `BORDER` style `1`) natively draws a persistent `2px` `#64A8FF` outline and auto-hides on maximized/fullscreen windows.

### Updated & Added
- Updated `scripts/19-window-diagnostics.sh` (fixed live Mutter DisplayConfig via PyGI `Gio.bus_get_sync`, added `focus-hint-outline-*` fields), `scripts/19-window-management.sh` (`--dock-preview` now sets `'minimize-or-previews'`), and `scripts/19-window-management-verify.sh`.
- Created `scripts/19-rendering-diagnostics.sh`, `scripts/19-animation-test.sh` (controlled `test0–test4` A/B test runner with auto-restore & fresh `--since` counts), and `scripts/19-focus-indicator.sh` (`#64A8FF` thin `2px` outline, `--apply`/`--rollback`).
- Created `docs/PHASE_19A3_MULTITASKING.md` and `docs/RENDERING_TEST_GUIDE.md`; updated `TASKS.md`.

### Verification
- `bash -n` OK on all 7 scripts; dry-run outputs verified (`minimize-or-previews`, `focus-hint: 0 -> 3`, `outline-size: 8 -> 2`, `border-radius: 8 -> 12`, `'rgb(100,168,255)'`). Zero live changes made in sandbox.


---

## [0.16.1] — 2026-12-27 (Antigravity Standalone IDE Sandbox Repair Prepared)

### Root Cause Confirmed
- Ubuntu `26.04.1 LTS` enforces `kernel.apparmor_restrict_unprivileged_userns = 1`. Working `antigravity-app` (`/opt/Antigravity/antigravity-app`) ships `/etc/apparmor.d/antigravity-app` granting `userns,`. Extracted Standalone IDE (`~/.local/opt/antigravity-ide`) has no `userns` profile, falls back to user-owned `chrome-sandbox`, and aborts at `setuid_sandbox_host.cc:166`.

### Added
- 4 scripts: `scripts/19-ide-diagnostics.sh` (read-only), `scripts/19-ide-repair.sh` (verified official `.deb`/`.tar.gz` → root-protected `/opt/antigravity-ide`, `chrome-sandbox` `root:root 4755`, minimal `/etc/apparmor.d/antigravity-ide` `userns` profile mirroring `antigravity-app`, updates launcher + `Super+Shift+I`, preserves `antigravity-app` + `Super+Shift+A` + `~/.local/opt/antigravity-ide`), `scripts/19-ide-verify.sh` (`--launch-test`), `scripts/19-ide-rollback.sh`.
- Doc: `docs/ANTIGRAVITY_IDE_REPAIR.md`; updated `TASKS.md`.

### Verification
- `bash -n` OK on all 4 scripts; preflight tests verified SHA-256 mismatch rejection, valid tarball dry-run, and path-traversal rejection. Zero live changes made in sandbox.


---

## [0.16.2] — 2026-12-27 (Least-Privilege Refinement: AppArmor UserNS First, No Default Setuid)

### Changed
- Refined `scripts/19-ide-repair.sh` to keep `chrome-sandbox` at **`root:root 0755` (NO setuid bit)** by default and use `/etc/apparmor.d/antigravity-ide` (`userns,`) as the primary repair method.
- Added explicit opt-in `--enable-setuid-fallback` (with separate `YES_SETUID` prompt) ONLY if the namespace sandbox fails.
- Explicitly distinguished **locally calculated SHA-256** from **independently verified publisher checksum** (`--sha256`).
- Updated `scripts/19-ide-verify.sh` to accept `root:root:755` + active AppArmor `userns` profile as `[PASS]` (and allow `nosuid` `/opt` when AppArmor `userns` is active).
- Updated `docs/ANTIGRAVITY_IDE_REPAIR.md` and `TASKS.md`. Zero privileged changes executed in sandbox.


---

## [0.17.0] — 2026-12-27 (Phase 19A.4 Verified & Phase 19B App Grid + Icon Consistency Prepared)

### Recorded Host Milestone (Phase 19A.4)
- **`PASS=18 FAIL=0 WARN=0`** — Antigravity IDE startup confirmed by user under protected `/opt/antigravity-ide`, AppArmor `userns` profile loaded, `chrome-sandbox` `root:root 0755`, existing `antigravity-app` preserved.
- **Final approved window-control preference:** Native right-side `:minimize,maximize,close` (custom traffic-light GTK CSS removed).
- **Display scaling policy:** Entirely user-managed (obsolete mandatory `125%` check retired). Phase 13 and Clipboard Indicator remain deferred.

### Added (Phase 19B)
- 5 non-root scripts: `scripts/19-app-grid-audit.sh` (read-only), `scripts/19-app-grid.sh` (native GNOME 50 folders, skips `<2` visible non-Dock apps, preserves unrelated folders & Dock favorites), `scripts/19-app-icons.sh` (local Papirus green `whatsapp.svg` + official Google `gstatic.com` Gemini sparkle SVG, rejects HTML/executables/`<script>`, updates `Icon=` only), `scripts/19-app-grid-verify.sh`, `scripts/19-app-grid-rollback.sh` (`--folders` / `--icons` / `--all`).
- Docs: `docs/PHASE_19B_APP_GRID.md` and `docs/APPLICATION_ORGANIZATION.md`; updated `TASKS.md`.

### Verification
- `bash -n` OK on all 5 scripts; isolated fake-`HOME` suite passed (HTML & `<script>` SVG rejection, `Icon=`-only update preserving `Exec`/`StartupWMClass`, verify `FAIL=0`, full byte-for-byte rollback). Zero live host changes made in sandbox.


---

## [0.18.0] — 2026-12-27 (Phase 19B.2: Independent Web App Identity & Dock Integration)

### Root Cause
- Brave `--app=https://... --class=...` URL launchers ignore `--class` under native GNOME Wayland, reporting `app_id = brave-browser` and grouping WhatsApp/Gemini under Brave's Dock icon.

### Added
- 4 non-root scripts: `scripts/19-webapp-audit.sh` (read-only), `scripts/19-webapp-integration.sh` (discovers genuine Brave `--app-id=` PWAs dynamically, migrates `Super+Shift+W/G`, replaces pinned Dock slots in-place, updates `Communication` folder, optional `--retire-old` sets `NoDisplay=true` after backup), `scripts/19-webapp-verify.sh` (6 explicit checks distinguishing launcher icons, metadata, manual live Dock check, profile, shortcut, duplicates), `scripts/19-webapp-rollback.sh`.
- Doc: `docs/WEBAPP_DOCK_INTEGRATION.md` (manual Brave PWA install + Looking Glass `lg` guide).

### Changed
- Updated `scripts/14-gemini-setup.sh` and `scripts/15-whatsapp-setup.sh` to skip recreating duplicate `--app=` launchers when native Brave PWAs already exist. Updated `TASKS.md`. Zero live changes made in sandbox.


---

## [0.19.0] — 2026-12-27 (Phase 19B.2 Verified & Phase 19C Nautilus File Manager Prepared)

### Recorded Host Milestone (Phase 19B.2)
- **`PASS=10 FAIL=0 WARN=2`** — WhatsApp & Gemini native Brave PWAs integrated, 1 visible launcher per app, old custom launchers hidden with `NoDisplay=true`. Independent runtime Dock grouping remains pending manual visual confirmation.

### Added (Phase 19C)
- 4 non-root scripts: `scripts/19-files-audit.sh` (read-only), `scripts/19-files-configure.sh` (adds up to 5 existing workspace bookmarks to `~/.config/gtk-3.0/bookmarks` + ensures verified native sorting/double-click/hidden/Trash/thumbnail prefs without forcing global list-view), `scripts/19-files-verify.sh`, `scripts/19-files-rollback.sh` (independent `--bookmarks` / `--preferences` / `--all`, preserves post-install user bookmarks & symlinks).
- Doc: `docs/FILE_MANAGER_GUIDE.md`; updated `TASKS.md`.

### Verification
- `bash -n` OK on all 4 scripts; isolated fake-`HOME` suite passed 4/4 (missing-dir skip, duplicate URI detection, double-apply idempotency, verify `FAIL=0`, post-edit rollback preservation). Zero live host changes made in sandbox.


---

## [0.20.0] — 2026-12-27 (Phase 19C Verified & Phase 19D Native Touchpad/Input Prepared)

### Recorded Host Milestone (Phase 19C)
- **`PASS=22 FAIL=0 WARN=0`** — 5 new workspace bookmarks added (10 total, zero duplicates), existing Nautilus list-view preserved.

### Added (Phase 19D)
- Audited `FTCS1000:00 2808:0101 Touchpad` (FocalTech clickpad, 5-finger MT Protocol B, no pressure axis — relies on `disable-while-typing`) + external `A4Tech USB Mouse` and `COMPANY 2.4G Device Mouse` (untouched).
- 4 non-root scripts: `scripts/19-input-audit.sh` (read-only, zero keystroke capture), `scripts/19-input-configure.sh` (dry-run default, `--apply`, `click-method='fingers'`, `accel-profile='adaptive'`, preserves `natural-scroll`/`speed` unless explicitly passed, keeps `send-events='enabled'`), `scripts/19-input-verify.sh`, `scripts/19-input-rollback.sh`.
- Docs: `docs/TOUCHPAD_GESTURES.md` (A/B/C/D gesture table + manual physical checklist) and `docs/INPUT_PRODUCTIVITY_GUIDE.md`; updated `TASKS.md`.

### Verification
- `bash -n` OK on all 4 scripts; live sandbox hardware audit & dry-run tests (default + `--traditional-scroll --speed 0.25` + rollback) passed cleanly. Zero live changes made in sandbox.


---

## [0.21.0] — 2026-12-27 (Phase 19D Verified & Phase 19E Final System Review)

### Recorded Host Milestone (Phase 19D)
- **`PASS=10 FAIL=0 WARN=0`** — `FTCS1000` touchpad configured (`tap-to-click`, `tap-and-drag`, 2-finger scroll, `click-method='fingers'`, `accel-profile='adaptive'`, `natural-scroll=true`, `speed=0.0`, DWT `true`), external mice preserved. Physical gestures remain pending manual confirmation.

### Added (Phase 19E — Read-Only Audit & Reconciliation)
- Script: `scripts/19-final-audit.sh` (`chmod +x`, `bash -n` OK, zero sudo/deletions/credential access).
- Docs: `docs/FINAL_SYSTEM_AUDIT.md`, `docs/CLEANUP_RECOMMENDATIONS.md` (A–E matrix), `docs/FINAL_CONFIGURATION.md` (single source of truth), `docs/PHASE_20_READINESS.md`.
- Updated `MASTER_PLAN.md`, `PROJECT_REQUIREMENTS.md`, and `TASKS.md` to reflect final approved state (native right-side controls, no traffic-light CSS, user-managed scaling, protected `/opt/antigravity-ide`).

### Key Findings
- **`libflashrom1`, `libftdi1-2`, `libjcat1`** are reverse-dependencies of `fwupd`/`libfwupd3` → **KEEP** (do NOT run `sudo apt autoremove`).
- Flagged superseded scripts (`14-antigravity-ide-{install,fix}.sh`, `14-ai-{dock,shortcuts}.sh`, `15-shortcuts.sh`, `19-window-controls.sh`).
- Storage healthy (`241M` APT cache, `1.7G` snap dir, `17M` journal, `452K` backups, `144K` logs); PSI `0.00`/`0.00`.
- Unresolved security accurately retained: Intel GDS (`06-8e-0c`, `0x100`), MMIO SMT exposure, Secure Boot (`Setup Mode`).
- **Zero packages, files, services, or settings modified.** Stopping before Phase 20.


---

## [0.22.0] — 2026-12-27 (Phase 19E Host Verified & Phase 20A Recovery Automation Built)

### Recorded Host Milestone (Phase 19E)
- `410 GiB` free · `8.7 GiB` avail RAM · `152 KiB` swap · PSI `0.00`/`0.00` · Boot `22.367s` · `0` failed units · Autostart empty · UFW enabled · SSD TRIM enabled · `74` manual APT / `1754` dpkg · `10` Nautilus bookmarks. Old `~/.local/opt/antigravity-ide` (`623 MB`, zero active refs) preserved until backup verification.

### Added (Phase 20A)
- Modular portable recovery suite under `recovery/`: `setup.sh` (read-only default, zero hardcoded `/home/mahdi`), 5 allowlisted modules (`desktop`, `terminal`, `applications`, `input`, `restore-config`), `manifests/{applications.json,modules.json,exclusions.txt}`, `configs/`, `assets/`, `tests/test-recovery.sh`, `README.md`.
- 3 scripts: `scripts/20-recovery-audit.sh`, `scripts/20-backup.sh` (allowlist-only, sanitized Git config, separated `hardware/monitors.xml`, `SHA256SUMS`, `manifest.json`, extraction test), `scripts/20-backup-verify.sh` (outer/inner SHA-256, traversal & forbidden-credential rejection).
- 6 docs: `BACKUP_GUIDE.md`, `FRESH_INSTALL_GUIDE.md`, `DISASTER_RECOVERY.md`, `PRIVATE_DATA_BACKUP.md`, `EXTERNAL_BACKUP_GUIDE.md`, `MAINTENANCE_GUIDE.md`.
- Updated `MASTER_PLAN.md`, `PROJECT_REQUIREMENTS.md`, and `TASKS.md`.

### Verification
- `recovery/tests/test-recovery.sh` passed (syntax on all 9 scripts, JSON manifests, zero duplicate modules, zero hardcoded `/home/mahdi`, zero superseded configs, isolated backup/verify, checksum mismatch rejection, path-traversal rejection, credential exclusion rejection, and simulated fake-`HOME` restore skipping `monitors.xml` by default). Zero live host changes or final archives created inside sandbox.


---

## [0.23.0] — 2026-12-27 (Phase 20B: Backup Completeness Repair & Self-Contained Toolkit)

### Recorded Host Milestones
- Two Timeshift snapshots preserved: `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`) & `2026-12-27_03-53-06` (`HellsKitchen-Final-Stable`).
- Initial archive `backups/portable-20261227-035251.tar.gz` (`32 KiB`, integrity `PASS=4 FAIL=0`) preserved untouched; manual inventory review caught missing wallpaper, `hellskitchen.zsh`, `recovery/` toolkit, docs, and targeted `dconf` exports.

### Fixed & Added
- Upgraded `scripts/20-backup.sh` (resolves extensionless `$HOME/.config/background` wallpaper via magic bytes, captures `hellskitchen.zsh` from both paths + portable managed block, `gitignore_global` + templates, `inventories/brave-pwas.json`, 6 missing targeted `dconf` exports, self-contained `recovery/` + `scripts/20-*.sh` + 7 docs + `START-HERE.md`, drops obsolete URL-mode launchers, enforces `0700`/`0600` permissions, manifest schema v2).
- Upgraded `scripts/20-backup-verify.sh` to 6 distinct sections (**A–F**) — missing required components strictly `[FAIL]` with non-zero exit.
- Updated `recovery/modules/restore-config.sh` (dynamic target-`$HOME` wallpaper URI restore, `hellskitchen.zsh`, `gitignore_global`, `git-templates`) and `recovery/tests/test-recovery.sh` (standalone extracted-archive execution as different user/HOME, missing-component rejection, `0700`/`0600` check).
- Created `recovery/START-HERE.md`, `docs/BACKUP_COMPLETENESS_REPORT.md`, `docs/PORTABLE_RECOVERY_CHECKLIST.md`; updated `TASKS.md`.

### Verification
- `test-recovery.sh` passed cleanly (`PASS=13 FAIL=0`) including standalone extracted-archive execution as a different user/HOME and missing-`hellskitchen.zsh` failure detection.
- Confirmed `20-backup-verify.sh` now detects and fails non-zero on every gap in preserved `portable-20261227-035251.tar.gz`. Zero live changes made.


---

## [0.23.1] — 2026-12-27 (Phase 20B.2: Schema-Aware dconf Export & Verification Fix)

### Investigated
- `backups/portable-20261227-035948.tar.gz` (`5.5 MiB`, `PASS=34 FAIL=1 WARN=0`, preserved untouched): `dconf/wm-keybindings.ini` was `0 B` because all `84` keys in `org.gnome.desktop.wm.keybindings` use Ubuntu defaults (custom bindings live in `media-keys.ini` `2,229 B` & `shell-keybindings.ini` `52 B`).

### Changed
- `scripts/20-backup.sh` (manifest schema v3): added PyGI `Gio.Settings.get_user_value()` accounting (`schema_exists`, `dconf_export_ok`, `dconf_exit_code`, `explicit_override_count`, `effective_key_count`, `defaults_only`), real exit-code checking, `dconf/effective/<name>.json` reference exports, and lost-override consistency guard.
- `scripts/20-backup-verify.sh`: accepts empty `.ini` ONLY when manifest proves valid default-only capture + effective reference file; strictly fails non-zero for missing files, bad schema, failed `dconf`, lost overrides, or corrupted manifests.
- `recovery/tests/test-recovery.sh`: added all 8 isolated positive/negative fixture tests. Updated `docs/BACKUP_COMPLETENESS_REPORT.md` and `TASKS.md`. Zero live changes; both existing archives & both Timeshift snapshots preserved.


---

## [0.23.2] — 2026-12-27 (Phase 20B.3: Standalone Recovery Portability & Counter Fix)

### Host Evidence Recorded
- `backups/portable-20261227-040308.tar.gz` verified `PASS=31 FAIL=0 WARN=0` (all 3 archives & both Timeshift snapshots preserved).
- Standalone test failed (`PASS=12 FAIL=1`, exit `1`): nested backup missed `configs/hellskitchen.zsh` & `configs/ptyxis-palettes/hellskitchen-graphite.palette`; summary showed `WARN=0` instead of `WARN=5`.

### Fixed
- `scripts/20-backup.sh`: dual repo/extracted-archive resolution (`live-home` → `repo-config` → `archive-bundled` ONLY when `manifest.json` present) + `config_sources` manifest tracking.
- `recovery/modules/terminal.sh`: resolves both repo and extracted-archive layouts cleanly.
- `scripts/20-backup-verify.sh`: propagates every Python `PASS|`/`WARN|`/`FAIL|` line directly into Bash counters (`WARN=5` exact!).
- `recovery/tests/test-recovery.sh`: full isolated XDG + `GSETTINGS_BACKEND=memory` suite with SHA-256 restored-file hash checks, nested backup from restored `$HOME`, and exact `WARN=5` assertion.

### Verification
- Executed bundled `./recovery/tests/test-recovery.sh` **from inside a newly extracted isolated archive** (no D-Bus, Wayland, Display, or `XDG_RUNTIME_DIR`; `GSETTINGS_BACKEND=memory`): **`PASS=13 FAIL=0`**, **`STANDALONE_EXIT_CODE=0`**. Updated docs & `TASKS.md`. Zero live host changes.


---

## [0.24.0] — 2026-12-27 (Phase 19H: Lightshot Assessment & Windows-Style Clipboard History)

### Audited (Lightshot via Wine)
- Confirmed Wine not installed (`apt-get -s install wine`: `12` pkgs, `199.9 MiB` download before `wine32`). Documented Wayland incompatibility (framebuffer isolation → black screen, blocked global `PrintScreen`, dual-monitor mismatch). **Not installed**; `Print` and `Super+Shift+S` preserved; native alternatives noted (`flameshot 13.3.0`, `ksnip 1.10.1`, not installed).

### Added (Clipboard History — `clipboard-history@manouchehr`, ID `10613`)
- 4 non-root scripts: `scripts/19h-audit.sh` (read-only), `scripts/19h-clipboard-apply.sh` (dry-run default, explicit `--apply`, dynamic `--schemadir` discovery, frees `<Super>v` while preserving `<Super>m`, never backs up clipboard contents), `scripts/19h-verify.sh`, `scripts/19h-rollback.sh`.
- Added `clipboard-history@manouchehr` / `clipboard-history` to `recovery/manifests/exclusions.txt` (prevents runtime cache from entering portable backups).
- Updated `TASKS.md`. Zero live changes, zero duplicate clipboard managers, zero cleanup/GitHub push.


---

## [0.25.0] — 2026-12-28 (YouTube/Facebook PWAs & Phase 21 WhiteSur Option A Prepared)

### Added
- `scripts/19b-social-webapps.sh` — native Brave PWA integration for YouTube & Facebook (local Papirus red/blue SVGs, keeps Brave default, optional `--pin-dock`, `--rollback`).
- Phase 21 (user-approved **Option A**): `scripts/21-whitesur-icons-apply.sh`, `21-whitesur-icons-verify.sh`, `21-whitesur-icons-rollback.sh` — installs official open-source `WhiteSur-dark` & `WhiteSur-cursors` (`24px`) strictly to `~/.local/share/icons/` (no `sudo`, zero GTK/Libadwaita override, preserves right-side native `:minimize,maximize,close` & `42px` Dock).
- Updated `TASKS.md`. Zero live changes made inside sandbox.


---

## [0.26.0] — 2026-12-28 (Wi-Fi Power-Save Fix Prepared)

### Diagnosed
- Live `wlp0s20f3` (`Intel Wireless-AC 9462`, `QuZ-a0-jf-b0-77.ucode`): 5 GHz Ch 161 (`80 MHz`), `-50 dBm`, **`390/390 MBit/s`**, BT off, zero errors. Only confirmed OS throttle: `wifi.powersave = 3` (`on`) and `iwlmvm.power_scheme = 2` (`balanced`).

### Added
- `scripts/wifi-diagnose.sh` (read-only live link diagnostic, redacted SSID/BSSID).
- `scripts/wifi-optimize.sh` (`--dry-run` / `--apply` / `--verify` / `--rollback`) creating 2 reversible drop-in configs (`99-hellskitchen-wifi-powersave-off.conf`, `99-hellskitchen-iwlmvm-active.conf`) + immediate `iw set power_save off`. Updated `TASKS.md`. Zero live changes made in sandbox.


---

## [0.27.0] — 2026-12-28 (LaTeX Zero-Clutter Complete, TeXstudio Removed & Full Report)

### Verified Complete
- **Wi-Fi optimization:** Confirmed both drop-in files present (`wifi.powersave = 2`, `options iwlmvm power_scheme=1`); live `Power save: off`, `-44 dBm`, `433.3 MBit/s` RX; Speedtest `84.40 Mbps` down / `60.14 Mbps` up / `13 ms` ping. Note: `iwlmvm.power_scheme` currently `2` until next reboot.
- **Google Chrome:** Confirmed `google-chrome-stable 159.0.8154.112-1` installed; `brave-browser 1.101.68` remains default browser.
- **Phase 22 LaTeX:** Confirmed `texlive-full 2025.20260124-1` installed, `backups/phase22-latex-20261228-124017/` marker present, zero-clutter `$aux_dir` workflow verified (`main.tex`, `references.bib`, `main.pdf` only; Bangla `xelatex` OK) for **Antigravity IDE (`LaTeX Workshop`)**.
- **TeXstudio removed:** Confirmed absent (`dpkg-query: no packages found matching texstudio`).
- **Host execution markers noted:** `backups/phase19b-social-20261228-110159/` (YouTube/Facebook PWAs), `backups/phase19h-clipboard-20261227-051453.tsv` (`clipboard-history@manouchehr`), and `backups/phase21-whitesur-20261228-111221.tsv` (WhiteSur Option A).

### Added
- `docs/HELLSKITCHEN_COMPLETE_REPORT.md` — concise complete workstation summary covering all phases (01 → 22), recovery status, unresolved security findings, and final follow-ups. Updated `TASKS.md`. No public IP recorded.
