# Implementation Checklist — HellsKitchen OS *(Reconciled 2026-12-26)*

> **Legend:** `[x]` Verified Complete · `[ ]` Pending · `⏳` Pending Host Run · `⏸️` Deferred · `🚫` Cancelled  
> Historical audit logs preserved in `SYSTEM_REPORT.md`, `HARDWARE_REPORT.md`, `CHANGELOG.md`, and `docs/`.

---

## Completed & Host-Verified Milestones
- [x] **Phase 01** — Comprehensive read-only system audit
- [x] **Baseline Backup** — `backups/baseline-20261226-213620/` (**`14/14`** SHA-256 OK)
- [x] **User-Session Backup** — `backups/user-session-20261226-220719/` (**`17/17`** SHA-256 OK)
- [x] **Timeshift Snapshot** — `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`, `RSYNC`, Status OK)
- [x] **Intel Graphics Acceleration** — `iHD`, OpenGL, Vulkan, H.264/HEVC/VP9 decode verified
- [x] **Audio Troubleshooting** 🚫 **CANCELLED** (built-in speakers work; USB sound card preserved untouched)
- [x] **Phase 08 — Native Desktop Transformation** — **`PASS: 35 / FAIL: 0 / WARN: 0`** + Graphite Blue wallpaper
- [x] **Phase 09 — Visual Assets & Static Glass** — **`PASS: 27 / FAIL: 0 / WARN: 0`** (Blur My Shell v81, `361,528 KB` RSS, `0` JS errors)
- [x] **Phase 10 — Keyboard Productivity & Search** — **`PASS: 17 / FAIL: 0 / WARN: 1`** (`Super+Q` skipped, `Alt+F4` kept)
- [x] **Phase 11 — Developer Terminal** — **`PASS: 22 / FAIL: 0 / WARN: 0`** (Zsh `5.9` `69.1 ms`, Bash `28.2 ms` kept as `$SHELL`, Starship `1.22.1`)
- [x] **Phase 12 — Git & GitHub Setup** — **`PASS: 44 / FAIL: 0 / WARN: 0`** (`HEAD` check fixed; GitHub HTTPS keyring auth complete)

## Deferred (On-Demand Policy)
- [ ] ⏸️ **Phase 13 — Programming Environment** — **`DEFERRED — ON-DEMAND INSTALLATION`** (scripts & templates preserved in `scripts/` and `templates/`)
- [ ] ⏸️ Docker, PostgreSQL, MySQL, Java, Flutter, Android Studio, ML frameworks, Playwright/Puppeteer/MCP

## Phase 14 — Essential AI Apps, Obscura & AI Workspace
- [x] App audit completed (`antigravity-app 2.43.1` & `firefox` confirmed installed; `brave-browser`, `chatgpt`, `antigravity`, `gemini`, `obscura` absent)
- [x] Official Linux sources & compatibility verified (`brave.com/linux`, `learn.chatgpt.com`, `antigravity.google/download`, `github.com/h4ckf0r0day/obscura`)
- [x] Created 15 reusable prompts (`configs/ai-workspace/Prompts/`)
- [x] Created & syntax-verified 11 scripts (`scripts/14-*.sh`)
- [x] Verified zero conflicts for `Super+Shift+{C,G,I,H}`
- [x] Created `docs/PHASE_14_IMPLEMENTATION.md`, `AI_APPLICATIONS.md`, `AI_PRODUCTIVITY_GUIDE.md`, `AI_PROMPT_INDEX.md`, `OBSCURA_GUIDE.md`; updated `AI_WORKFLOW.md`
- [ ] ⏳ **Pending Host Execution:** `14-brave-install.sh`, `14-chatgpt-install.sh`, `14-antigravity-ide-install.sh`, `14-gemini-setup.sh`, `14-obscura-install.sh` + `14-obscura-verify.sh`, `14-ai-workspace.sh`, `14-ai-shortcuts.sh`, `14-ai-dock.sh`, `14-ai-verify.sh`
- [ ] ⏳ **Manual Sign-In:** ChatGPT Desktop, Antigravity Standalone IDE, Gemini Web App

## Unresolved Security Findings *(Still Pending)*
- [ ] Enable & verify host **UFW firewall** (`ufw.conf` baseline = `ENABLED=no`; live status unverified)
- [ ] Verify live **AppArmor** enforcement (`sudo /usr/sbin/aa-status`)
- [ ] Keep **CPU GDS (`Vulnerable`)** monitored via automatic `intel-microcode` updates (do not disable SMT)
- [ ] **Secure Boot** (`disabled / Setup Mode`) — leave untouched unless Live USB recovery media is prepared & BIOS enrollment verified


---

## Phase 15 — Essential Daily Applications (2026-12-27)
- [x] Recorded Phase 14 host completion (**`PASS: 25 / FAIL: 0 / WARN: 0`**)
- [x] Audited existing apps (zero duplicates, no LibreOffice, `Noto Sans Bengali` ready, `vlc 3.0.23-1` & `gnome-sushi 50.0` verified, `telegram-desktop` absent in APT)
- [x] Verified Clipboard Indicator (`#779`, v71+) supports GNOME Shell `50`
- [x] Caught `Super+V` conflict with `toggle-message-tray` (skipped; recommend `Super+Shift+V`)
- [x] Created Obsidian vault structure + `Home.md` + 10 Markdown templates (`configs/obsidian-vault/`)
- [x] Created & syntax-checked 12 scripts (`scripts/15-*.sh`) + 6 docs (`docs/`)
- [ ] **Pending Host Run:** Install `vlc`+`gnome-sushi`, download official `.deb`/`.tar.xz` (ONLYOFFICE, Obsidian, LocalSend, Telegram), run vault/WhatsApp/Clipboard/shortcuts/verify scripts


---

## Phase 15 Completion & Phase 18 Security Audit (2026-12-27)
- [x] **Phase 15 Completed:** Host verification **`PASS: 9 / FAIL: 0 / WARN: 1`** (all 7 selected apps installed/configured: ONLYOFFICE `10.0.0-169`, Obsidian `1.16.2`, VLC `3.0.23-1`, LocalSend `1.19.1+66`, WhatsApp Web App, Telegram Desktop, GNOME Sushi `50.0`)
- [ ] ⏸️ **Clipboard Indicator:** Intentionally skipped by user — marked **Deferred**
- [x] **Phase 18 — Read-Only Security & Privacy Audit:** Created `scripts/18-security-audit.sh` + 4 docs (`PHASE_18_SECURITY_AUDIT.md`, `SECURITY_RECOMMENDATIONS.md`, `PRIVACY_CHECKLIST.md`, `APPLICATION_UPDATE_POLICY.md`)
- [ ] **Pending Review / Host Checks:** Enable UFW (SEC-01 **High**), verify live `aa-status` / `ss -tulpn` / `timeshift --list` / host `~/.ssh` perms (`700`), monitor GDS microcode updates (SEC-03)


---

## Phase 18B — Minimal Security Hardening (2026-12-27)
- [x] Recorded verified host audit facts: AppArmor `242` loaded / `161` enforcing, `~/.ssh` `700` / private key `600`, TCP listeners loopback-only, Timeshift healthy
- [x] Identified Python3 UDP port `3702` process: **`wsdd 2:0.8-5ubuntu1`** (legitimate Ubuntu dependency of `ubuntu-desktop-minimal` & `gvfs-backends`)
- [x] Verified no conflicting firewall managers (`firewalld`/`shorewall`/`ferm` absent; `nftables.service` inactive) & verified IPv4/IPv6 defaults
- [x] Investigated Intel GDS (`06-8e-0c`, `0x100`, no `mitigations=off`/`gather_data_sampling=off` flags in cmdline)
- [x] Built & validated 4 scripts: `18-firewall.sh` (read-only default, `--apply` + `YES` confirm), `18-firewall-verify.sh`, `18-firewall-rollback.sh`, `18-cpu-security-check.sh`
- [x] Created `docs/PHASE_18B_HARDENING.md` (+ optional trusted-LAN LocalSend `53317` rule docs)
- [ ] **Pending Host Run:** `sudo /home/mahdi/Ubuntu-Setup/scripts/18-firewall.sh --apply` → `sudo /home/mahdi/Ubuntu-Setup/scripts/18-firewall-verify.sh`


---

## Phase 17A — Performance, Battery & Resource Audit (2026-12-27)
- [x] Recorded confirmed security milestone: **UFW enabled manually (`PASS=6 FAIL=0 WARN=0`)**, incoming `deny`, outgoing `allow`, routed disabled, logging `low`, no LocalSend exception; Intel GDS unresolved
- [x] Executed strictly read-only sandbox audits (CPU/thermals/throttle, memory/PSI/swap/ZRAM/Zswap, battery `70.08%`, storage `33G`/`411G`, caches, snap revisions, GPU freq)
- [x] Verified Blur My Shell static blur overhead from historical host log: **`+2.2 MiB` RSS** (`359,276 KB` → `361,528 KB`)
- [x] Created & syntax-checked 4 scripts: `17-performance-audit.sh`, `17-performance-monitor.sh` (`--idle`/`--workload`/`--battery`), `17-battery-audit.sh`, `17-storage-audit.sh`
- [x] Created `docs/PHASE_17A_PERFORMANCE_AUDIT.md`, `docs/PERFORMANCE_BASELINE.md`, `docs/OPTIMIZATION_RECOMMENDATIONS.md`
- [ ] **Pending Host Run:** Run audit & timed `--idle`/`--workload`/`--battery` monitors to collect real host PSS, boot, wattage & app metrics before designing Phase 17B


---

## Phase 17B — Targeted Performance Optimization (2026-12-27)
- [x] Recorded verified host benchmarks: Idle `8.68%` CPU (`44.4°C`, `9,546 MiB` avail), Workload `9.60%` CPU (`42.5°C`, `9,589 MiB` avail), Battery **`6.07 W`** avg (`8.55 W` peak, `70.08%` health), Boot `22.367s`, `0` failed units, PSI `0.00`, `UFW` active
- [x] Audited `17-performance-monitor.sh` (guest time double-count note, 59-sample drift, `0.00 W` AC labeling, RSS vs PSS label, explained why idle ≈ workload: apps remained open!)
- [x] Investigated boot deps (`GRUB_TIMEOUT=0`, no network mounts in `/etc/fstab`, `NetworkManager-wait-online` & Plymouth kept default)
- [x] Created `scripts/17-idle-diagnostics.sh` (120s `/proc` interval profiler) & `scripts/17-performance-verify.sh` (`PASS=14 FAIL=0 WARN=0` in sandbox!)
- [x] Created `docs/PHASE_17B_OPTIMIZATION.md`, `docs/AI_APPLICATION_OPTIMIZATION.md`, `docs/BATTERY_OPTIMIZATION.md`
- [x] **No system tweaks applied** — defaults preserved (zero justified risky changes!)
- [ ] **Optional Host Run:** `./scripts/17-idle-diagnostics.sh` (120s) + `./scripts/17-performance-verify.sh`


---

## Phase 17B Host Verification & Phase 16 Bangla Prep (2026-12-27)
- [x] **Phase 17B Host Verified:** **`PASS=14 FAIL=0 WARN=0`**, Idle CPU **`0.30%`** (120s), GNOME Shell `0.05%`, AI bg `0.02%`, **`11,570.2 MiB` avail**, **`47°C → 36°C`**, PSI `0.00`/`0.00`
- [x] **Phase 16 Audit:** `ibus` + `ibus-gtk{,3,4}` ready, `fcitx5` absent, **`Noto Sans Bengali` + `Noto Serif Bengali` (Regular & Bold) already installed**, `ibus-avro 1.2+git20230914-3` (`7.8 MB`, `0` remv) in official `resolute`
- [x] Created & validated 5 scripts (`scripts/16-bangla-*.sh`) + 3 docs (`PHASE_16_BANGLA.md`, `BANGLA_TYPING_GUIDE.md`, `ACADEMIC_FONT_GUIDE.md`)
- [x] **Phase 16 — Minimal Bangla Prep & Host Verification:** **`PASS=13 FAIL=0 WARN=0`** (`ibus-avro` installed & configured; `Noto Sans Bengali` & `Noto Serif Bengali` verified; **manual Bangla GUI typing test still unconfirmed**)

---

## Phase 19A — Premium Right-Side Coloured Window Controls (2026-12-27)
- [x] Verified installed toolkit versions (`GTK 3.24.52`, `GTK 4.22.4`, `Libadwaita 1.9.1`, `Yaru 26.04.5.1`, `GNOME Shell 50.1`) & confirmed `org.gnome.desktop.wm.preferences.button-layout` is writable
- [x] Created strictly scoped user-level CSS: `configs/window-controls/gtk3.css` and `configs/window-controls/gtk4.css` (`:minimize,maximize,close`, `#FEBC2E`, `#28C840`, `#FF5F57`, `14px` circles, `#48484A` backdrop dim, `#64A8FF` focus ring)
- [x] Created & `chmod +x` 3 scripts: `scripts/19-window-controls.sh`, `scripts/19-window-controls-verify.sh`, `scripts/19-window-controls-rollback.sh` (independent `--position-only` / `--colors-only` / `--all`, symlink-safe, preserves user edits)
- [x] Updated `scripts/08-desktop-native.sh`, `scripts/08-desktop-verify.sh`, and `scripts/09-visual-verify.sh` to recognize `:minimize,maximize,close` as the intentional Phase 19A override (historical backups untouched)
- [x] Validated `bash -n` across all 6 scripts & passed 4/4 isolated fake-`HOME` tests (dry-run/CSS, apply+verify+post-edit rollback, double-apply idempotency, symlink preservation)
- [x] Created `docs/PHASE_19A_WINDOW_CONTROLS.md` (with 15-app A/B/C/D compatibility matrix & manual visual checklist)
- [x] **Phase 19A — Right-Side Coloured Window Controls:** Host verification **`PASS=9 FAIL=0 WARN=0`** (native GTK traffic-light buttons work; non-GTK apps keep own controls)
- [ ] **Still Unconfirmed / Pending:** Manual Bangla GUI typing test; Intel GDS (`06-8e-0c`, `0x100`); Secure Boot (`Setup Mode`)

---

## Phase 19A.2 — Display Scaling, Window Management & Title Bar Consistency (2026-12-27)
- [x] Audited Phase 08/09/10/17/19A scripts & baseline `backups/user-session-20261226-220719/` (`monitors.xml` already had `eDP-1` at `1.25` & `HDMI-2` primary at `1.0`; `tiling-popup-all-workspace` was `true`; Mutter `center-new-windows` defaults `true`; Dock `click-action` defaults `'focus-or-appspread'`)
- [x] Audited Phase 19A CSS hitbox/resize safety (`24×24px` GTK4, `22×22px` GTK3; zero resize/drag/titlebar-height changes)
- [x] Created & `chmod +x` 4 scripts: `19-window-diagnostics.sh` (read-only), `19-window-management.sh` (dry-run default, `--apply`, component flags), `19-window-management-verify.sh`, `19-window-management-rollback.sh`
- [x] Created 3 docs: `docs/PHASE_19A2_WINDOW_FIX.md`, `docs/DISPLAY_SCALING.md`, `docs/APPLICATION_TITLEBARS.md`
- [x] `bash -n` OK on all 4 scripts + dry-run/rollback/XML verify tests passed
- [x] **Phase 19A.2 Diagnostic Completed:** Read host report `logs/phase19a2-diagnostics-20261227-024229.txt` (confirmed `center-new-windows=true`, `click-action='focus-or-appspread'`, `tiling-popup-all-workspace=true`, `eDP-1` reverted to `100%`, `focus-hint=0`, and repeated `stage views` / `size change accounting` / `scale-x/y = inf` errors)

---

## Phase 19A.3 — Window Management, Multitasking & Rendering Fix (2026-12-27)
- [x] Verified installed Ubuntu Dock `click-action='minimize-or-previews'` (`appIcons.js:662–683`) & confirmed no native hover-only preview exists
- [x] Verified installed Tiling Assistant `focus-hint=3` (`STATIC_OUTLINE` + `outline-style=1` `BORDER` + `2px` `#64A8FF`, auto-hides on maximized/fullscreen)
- [x] Updated `scripts/19-window-diagnostics.sh` (fixed live Mutter DisplayConfig via PyGI D-Bus), `19-window-management.sh` (target `'minimize-or-previews'`), and `19-window-management-verify.sh`
- [x] Created & `chmod +x` 3 scripts: `19-rendering-diagnostics.sh`, `19-animation-test.sh` (controlled `test0–test4` A/B runner with auto-restore & fresh `--since` counts), `19-focus-indicator.sh` (`--apply` / `--rollback`)
- [x] Created `docs/PHASE_19A3_MULTITASKING.md` and `docs/RENDERING_TEST_GUIDE.md`
- [x] `bash -n` OK on all 7 scripts + dry-run checks passed
- [ ] **Pending Host Run:** Apply safe multitasking fixes (`19-window-management.sh --apply --all-safe`), optional `19-focus-indicator.sh --apply`, set `eDP-1` to `125%` in GNOME Settings, and run `test0–test4` A/B rendering tests (no GUI fix claimed yet)

---

## Antigravity Standalone IDE Sandbox Repair (2026-12-27)
- [x] Confirmed root cause: Ubuntu `26.04.1` enforces `kernel.apparmor_restrict_unprivileged_userns = 1`; working `antigravity-app` has `/etc/apparmor.d/antigravity-app` (`userns,`), while extracted `~/.local/opt/antigravity-ide` lacks both root-protected `/opt` ownership and an AppArmor `userns` profile
- [x] Created & `chmod +x` 4 scripts (least-privilege refined): `19-ide-diagnostics.sh`, `19-ide-repair.sh` (protected `/opt/antigravity-ide`, **AppArmor `userns` primary**, **`chrome-sandbox` kept `root:root 0755`**, explicit `--enable-setuid-fallback` only if needed, distinguishes local hash vs publisher checksum), `19-ide-verify.sh` (accepts `755` + AppArmor `userns`), `19-ide-rollback.sh`
- [x] Created `docs/ANTIGRAVITY_IDE_REPAIR.md` (root cause, future update guide, native window-controls colour removal command, cleanup & rollback)
- [x] `bash -n` OK on all 4 scripts + preflight safety tests passed (checksum mismatch & path-traversal rejection verified)
- [x] **Phase 19A.4 — Antigravity IDE Repair & Native Controls Completed:** Host verification **`PASS=18 FAIL=0 WARN=0`** — IDE startup confirmed by user under protected `/opt/antigravity-ide` + AppArmor `userns` profile + `chrome-sandbox` `root:root 0755`; `antigravity-app` preserved; **native right-side `:minimize,maximize,close` approved** (custom traffic-light CSS removed); display scaling is **user-managed** (obsolete mandatory `125%` check retired)

---

## Phase 19B — Premium Application Grid Organization & Icon Consistency (2026-12-27)
- [x] Audited 37 visible system/snap desktop apps + schemas (`org.gnome.desktop.app-folders`, `org.gnome.desktop.app-folders.folder`, `org.gnome.shell.app-picker-layout`)
- [x] Verified icon sources: local green Papirus `/usr/share/icons/Papirus/64x64/apps/whatsapp.svg` for WhatsApp + official Google `gstatic.com` sparkle SVG for Gemini (avoided unrelated Papirus grey/orange `gemini.svg`)
- [x] Created & `chmod +x` 5 scripts: `19-app-grid-audit.sh`, `19-app-grid.sh` (skips `<2` visible non-Dock apps; preserves unrelated folders & Dock favorites), `19-app-icons.sh` (SVG/PNG validation, rejects HTML/scripts, updates `Icon=` only), `19-app-grid-verify.sh`, `19-app-grid-rollback.sh` (`--folders` / `--icons` / `--all`)
- [x] Created `docs/PHASE_19B_APP_GRID.md` and `docs/APPLICATION_ORGANIZATION.md` (before/after table)
- [x] `bash -n` OK on all 5 scripts + isolated fake-`HOME` icon apply/verify/rollback/HTML-XSS-rejection tests passed
- [ ] **Pending Host Execution:** Run `19-app-grid-audit.sh` → `19-app-grid.sh --dry-run` / `--apply` → `19-app-icons.sh --dry-run` / `--apply` → `19-app-grid-verify.sh` → visual confirmation in `Super+A` (no visual completion claimed yet)

---

## Phase 19B.2 — Independent Web App Identity & Dock Integration (2026-12-27)
- [x] Root cause confirmed: Brave `--app=https:// --class=` URL shortcuts report `brave-browser` under native GNOME Wayland (grouping under Brave's Dock icon); native Brave PWAs (`--app-id=` + `--profile-directory=`) give genuine separate window identity
- [x] Created & `chmod +x` 4 scripts: `19-webapp-audit.sh`, `19-webapp-integration.sh` (dynamic discovery, `--whatsapp`/`--gemini`/`--all`/`--retire-old`/`--keep-brave-icon`, preserves Dock slot & `Communication` folder), `19-webapp-verify.sh` (6 distinct checks; manual live Dock check noted honestly), `19-webapp-rollback.sh`
- [x] Updated `scripts/14-gemini-setup.sh` and `scripts/15-whatsapp-setup.sh` to skip recreating duplicate `--app=` launchers if native Brave PWAs exist
- [x] Created `docs/WEBAPP_DOCK_INTEGRATION.md` (manual Brave PWA install + GNOME Looking Glass `Alt+F2` → `lg` instructions)
- [x] **Phase 19B.2 — Native Web App Identity & Dock Integration:** Host verification **`PASS=10 FAIL=0 WARN=2`** — WhatsApp & Gemini native Brave PWAs integrated, exactly 1 visible launcher each, old custom launchers hidden (`NoDisplay=true`). Independent live Dock grouping remains subject to manual visual confirmation

---

## Phase 19C — File Manager & Workspace Organization (2026-12-27)
- [x] Audited `nautilus 1:50.2.2-0ubuntu0.2`, `gnome-sushi 50.0-0ubuntu0.1`, and GTK3/GTK4 FileChooser schemas (confirmed Nautilus 50 lacks per-folder GSettings view mode; global `default-folder-viewer` preserved untouched)
- [x] Created & `chmod +x` 4 scripts: `19-files-audit.sh`, `19-files-configure.sh` (dry-run default, `--apply`, `--bookmarks` / `--preferences` / `--all`, dedupes URI+label, skips absent dirs), `19-files-verify.sh`, `19-files-rollback.sh` (preserves post-install user bookmarks & symlinks)
- [x] Created `docs/FILE_MANAGER_GUIDE.md`
- [x] `bash -n` OK on all 4 scripts + 4/4 isolated fake-`HOME` tests passed
- [x] **Phase 19C — File Manager & Workspace Organization:** Host verification **`PASS=22 FAIL=0 WARN=0`** — 5 new workspace bookmarks added (10 total, zero duplicates), existing Nautilus list-view preserved

---

## Phase 19D — Native Touchpad, Mouse & Productivity Optimization (2026-12-27)
- [x] Hardware audit: **`FTCS1000:00 2808:0101 Touchpad`** (FocalTech I2C-HID clickpad, 5-finger MT Protocol B, no pressure/touch-major axis → `disable-while-typing` critical); external **`A4Tech USB Mouse`** & **`COMPANY 2.4G Device Mouse`** preserved untouched
- [x] Verified all 12 `org.gnome.desktop.peripherals.touchpad` keys/ranges (`libinput`/`evtest` CLI absent — zero packages installed)
- [x] Created & `chmod +x` 4 scripts: `19-input-audit.sh` (read-only, zero keystroke capture), `19-input-configure.sh` (dry-run default, `--apply`, optional `--natural-scroll`/`--traditional-scroll`/`--speed`/`--drag-lock`, keeps `send-events='enabled'`), `19-input-verify.sh`, `19-input-rollback.sh`
- [x] Created `docs/TOUCHPAD_GESTURES.md` (A/B/C/D gesture matrix + manual checklist) and `docs/INPUT_PRODUCTIVITY_GUIDE.md`
- [x] `bash -n` OK on all 4 scripts + audit & dry-run tests passed
- [x] **Phase 19D — Native Touchpad & Input:** Host verification **`PASS=10 FAIL=0 WARN=0`** (`tap-to-click`, `tap-and-drag`, 2-finger scroll, `click-method='fingers'`, `accel-profile='adaptive'`, `natural-scroll=true`, `speed=0.0`, DWT `true`, external mouse preserved; physical gestures pending manual confirmation)

---

## Phase 19E — Final System Review, Cleanup Audit & Reconciliation (2026-12-27)
- [x] Reconciled all phases (01 → 19D); flagged obsolete/conflicting scripts (`14-antigravity-ide-{install,fix}.sh`, `14-ai-{dock,shortcuts}.sh`, `15-shortcuts.sh`, `19-window-controls.sh`)
- [x] Verified `libflashrom1`, `libftdi1-2`, `libjcat1` are reverse-dependencies of `fwupd`/`libfwupd3` → **KEEP (do NOT run `apt autoremove`!)**
- [x] Created & `chmod +x` read-only `scripts/19-final-audit.sh` (`bash -n` OK, sandbox run passed)
- [x] Created `docs/FINAL_SYSTEM_AUDIT.md`, `docs/CLEANUP_RECOMMENDATIONS.md`, `docs/FINAL_CONFIGURATION.md`, `docs/PHASE_20_READINESS.md`
- [x] Updated `MASTER_PLAN.md`, `PROJECT_REQUIREMENTS.md`, `TASKS.md`, `CHANGELOG.md`
- [x] **Phase 19E — Host Final Audit Completed:** `410 GiB` free, `8.7 GiB` avail RAM, `152 KiB` swap, PSI `0.00`/`0.00`, boot `22.367s`, `0` failed units, autostart empty, UFW enabled, SSD TRIM enabled, `74` manual APT / `1754` dpkg, `10` Nautilus bookmarks. Old `~/.local/opt/antigravity-ide` (`623 MB`, zero active refs) preserved until backup verified

---

## Phase 20A — Backup, Recovery & Reinstallation Automation (2026-12-27)
- [x] Created `recovery/` toolkit (`setup.sh`, 5 allowlisted modules: `desktop`, `terminal`, `applications`, `input`, `restore-config`, plus `manifests/{applications.json,modules.json,exclusions.txt}`, `configs/`, `assets/`, `tests/test-recovery.sh`)
- [x] Created & `chmod +x` 3 scripts: `scripts/20-recovery-audit.sh`, `scripts/20-backup.sh` (allowlist-only, sanitized Git, separated `hardware/monitors.xml`, extraction test before success), `scripts/20-backup-verify.sh` (SHA-256 + path safety + forbidden credential rejection)
- [x] Created 6 guides: `BACKUP_GUIDE.md`, `FRESH_INSTALL_GUIDE.md`, `DISASTER_RECOVERY.md`, `PRIVATE_DATA_BACKUP.md`, `EXTERNAL_BACKUP_GUIDE.md`, `MAINTENANCE_GUIDE.md`
- [x] Updated `MASTER_PLAN.md`, `PROJECT_REQUIREMENTS.md`, `TASKS.md`, `CHANGELOG.md`
- [x] Isolated `test-recovery.sh` verification suite passing (zero hardcoded `/home/mahdi`, zero superseded configs, checksum/traversal/credential rejection & simulated restore verified)
- [x] **Timeshift Final Snapshot Confirmed:** `2026-12-27_03-53-06` (`HellsKitchen-Final-Stable`) & original `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`) both preserved
- [x] **Initial Portable Archive Preserved:** `backups/portable-20261227-035251.tar.gz` (`32 KiB`, integrity `PASS=4 FAIL=0`, manually caught incomplete!)

---

## Phase 20B — Backup Completeness Repair & Self-Contained Archive (2026-12-27)
- [x] Fixed `scripts/20-backup.sh`: resolves live wallpaper (`picture-uri-dark`/`picture-uri`/`$HOME/.config/background`, extensionless magic-byte detection), captures `hellskitchen.zsh` + portable `.zshrc` block, `gitignore_global` + templates, Brave PWA metadata (`inventories/brave-pwas.json`), all 6 missing targeted `dconf` exports (`background`, `screensaver`, `shell-favorites`, `shell-keybindings`, `gtk3/4-filechooser`), full self-contained `recovery/` + active `scripts/20-*.sh` + 7 docs + `START-HERE.md`, removes obsolete URL-mode launchers, enforces `0700`/`0600` permissions
- [x] Upgraded `scripts/20-backup-verify.sh` to 6 distinct sections (**A–F**); missing required components **FAIL non-zero**
- [x] Updated `recovery/modules/restore-config.sh` (restores wallpaper URI dynamically to target `$HOME`, `hellskitchen.zsh`, `gitignore_global`, `git-templates`; `monitors.xml` stays opt-in) & `recovery/tests/test-recovery.sh` (tests standalone extraction as different user/HOME, missing-component rejection, `0700`/`0600`)
- [x] Created `recovery/START-HERE.md`, `docs/BACKUP_COMPLETENESS_REPORT.md`, `docs/PORTABLE_RECOVERY_CHECKLIST.md`
- [x] **Phase 20B Archive Created:** `backups/portable-20261227-035948.tar.gz` (`5.5 MiB`, `PASS=34 FAIL=1` — single item: `0 B` default-only `dconf/wm-keybindings.ini`; **both** existing archives preserved!)

---

## Phase 20B.2 — Final Backup Verification Fix (2026-12-27)
- [x] Confirmed `dconf/wm-keybindings.ini` (`0 B`) is valid default-only (schema `org.gnome.desktop.wm.keybindings` exists, `84` keys; custom shortcuts live in `media-keys.ini` `2,229 B` & `shell-keybindings.ini` `52 B`; `gtk3-filechooser.ini` & `screensaver.ini` also default-only)
- [x] Upgraded `scripts/20-backup.sh` (manifest schema v3): PyGI `Gio.Settings.get_user_value()` override accounting, real `dconf dump` exit codes, `dconf/effective/<name>.json` reference snapshots (never forced on restore), consistency guard against lost overrides
- [x] Upgraded `scripts/20-backup-verify.sh`: accepts empty `.ini` **only** when manifest confirms schema OK + export OK + `0` explicit overrides + `defaults_only` + effective ref file; fails non-zero on missing files, bad schema, failed `dconf`, lost overrides, or corrupted manifests
- [x] Expanded `recovery/tests/test-recovery.sh` with all 8 positive/negative isolated dconf fixture tests (zero live GNOME backend access!)
- [x] Updated `docs/BACKUP_COMPLETENESS_REPORT.md`, `TASKS.md`, `CHANGELOG.md`
- [x] **Phase 20B.2 Archive Verified:** `backups/portable-20261227-040308.tar.gz` (`PASS=31 FAIL=0 WARN=0`; **all 3** archives `035251`, `035948`, `040308` preserved!)

---

## Phase 20B.3 — Standalone Recovery Portability Fix (2026-12-27)
- [x] Root causes fixed: (1) `20-backup.sh` & `recovery/modules/terminal.sh` lacked extracted-archive path resolution (`configs/hellskitchen.zsh`, `configs/ptyxis-palettes/...`, `configs/starship.toml`), (2) `20-backup-verify.sh` didn't propagate Python `[WARN]`/`[FAIL]` counts into Bash `SUMMARY`
- [x] Added `config_sources` tracking in `manifest.json` (`live-home` / `repo-config` / `archive-bundled` only inside extracted archive)
- [x] Expanded `recovery/tests/test-recovery.sh` (isolated XDG + `GSETTINGS_BACKEND=memory`, SHA-256 content-hash checks, nested backup from restored `$HOME`, exact `WARN=5` assertion)
- [x] **Reproduced from newly extracted isolated archive** (no D-Bus/Wayland/Display/`XDG_RUNTIME_DIR`, `GSETTINGS_BACKEND=memory`): **`PASS=13 FAIL=0`**, **`STANDALONE_EXIT_CODE=0`**, all 3 templates found in extracted `terminal.sh --dry-run`
- [ ] **Pending Host Execution:** Create NEW host archive (`20-backup.sh --apply`) → verify → run bundled `./recovery/tests/test-recovery.sh` from extracted archive (do not claim real fresh-OS restore from simulation alone!)
- [ ] **Pending After Complete Archive:** External backup copy; optional cleanup of old `~/.local/opt/antigravity-ide` (`623 MB`); manual checks (Bangla GUI typing, PWA Dock grouping, physical touchpad gestures)


---

## Phase 19H — Screenshot & Windows-Style Clipboard History (2026-12-27)
- [x] **Lightshot / Wine Audit:** Wine NOT installed (`apt-get -s install wine`: `12` pkgs, `199.9 MiB` amd64; more with `wine32`). **Incompatible** on native GNOME 50 Wayland dual monitors (framebuffer isolation → black screen, blocked global `PrintScreen` hook, coordinate mismatch). **Skipped Wine install**; preserved `Print` & `Super+Shift+S`; documented closest native alternatives (`flameshot 13.3.0`, `ksnip 1.10.1` — **NOT installed**).
- [x] **Clipboard History (`clipboard-history@manouchehr`, ID `10613`):** Zero competing clipboard managers found; caught `Super+V` conflict on `org.gnome.shell.keybindings.toggle-message-tray` (`['<Super>v', '<Super>m']` — keeps `Super+M` for notifications!). Added `clipboard-history@manouchehr` to `recovery/manifests/exclusions.txt`.
- [x] Created & `chmod +x` 4 scripts: `19h-audit.sh`, `19h-clipboard-apply.sh` (dry-run default, dynamic `--schemadir` key verification, zero guessed keys), `19h-verify.sh`, `19h-rollback.sh`.
- [ ] **Pending Host Execution:** Install `clipboard-history@manouchehr` via Extension Manager / EGO `10613` → `19h-audit.sh` → `19h-clipboard-apply.sh --dry-run` / `--apply` → `19h-verify.sh` → physical test (`Super+V`, `Super+M`, text/image copy, search, pin, auto-paste).


---

## Phase 21 — WhiteSur Icons & Cursors (Option A, 2026-12-28)
- [x] User approved: **Option A** (Icons + Cursor ONLY, zero GTK/Libadwaita theme override), **`WhiteSur-dark`**, **`WhiteSur-cursors` (`24px`)**, keep **right-side native `:minimize,maximize,close`**, keep **`42px` Dock**
- [x] Created & `chmod +x` 3 non-root scripts: `21-whitesur-icons-apply.sh` (shallow clone to `/tmp`, installs to `~/.local/share/icons/`, zero `sudo`, backs up 3 keys), `21-whitesur-icons-verify.sh`, `21-whitesur-icons-rollback.sh` (`--remove-files` optional)
- [x] Host backup marker present (`backups/phase21-whitesur-20261228-111221.tsv`); manual visual inspection of icons & cursor recommended


---

## Wi-Fi Speed Optimization (2026-12-28)
- [x] Diagnosed live `wlp0s20f3` (`Intel Wireless-AC 9462`): **5 GHz Ch 161 @ 80 MHz, `-50 dBm`, `390/390 MBit/s`**, BT off, zero firmware errors; **only confirmed OS bottleneck**: `Power save: on` (`wifi.powersave = 3`) & `iwlmvm.power_scheme = 2` (`balanced`)
- [x] Created & `chmod +x` `scripts/wifi-optimize.sh` (`--dry-run` / `--apply` / `--verify` / `--rollback`) — 2 minimal drop-ins (`wifi.powersave=2`, `iwlmvm power_scheme=1`)
- [x] **Wi-Fi Power Save Disabled (Host Verified):** `Power save: off`, **`signal: -44 dBm`**, **`rx bitrate: 433.3 MBit/s`** (`VHT-MCS 9 80MHz short GI` — **100% max** of AC 9462!), both drop-ins confirmed present, Speedtest **`84.40 Mbps` down / `60.14 Mbps` up / `13 ms` ping**
- [ ] **Pending Reboot:** `/sys/module/iwlmvm/parameters/power_scheme` currently `2` — switches to `1` (`active`) on next reboot


---

## Extra Browser, Social PWAs & Phase 22 Zero-Clutter LaTeX (2026-12-28)
- [x] **Google Chrome `159.0.8154.112-1`** installed (confirmed via `dpkg-query`); **Brave `1.101.68` remains default browser**
- [x] **YouTube & Facebook native Brave PWAs:** Host backup marker confirmed (`backups/phase19b-social-20261228-110159/`); manual visual Dock grouping check recommended
- [x] **Phase 22 — Zero-Clutter LaTeX Complete:** `texlive-full 2025.20260124-1` confirmed installed; `configs/latex/latexmkrc` + `scripts/22-latex-clean-setup.sh` applied (`backups/phase22-latex-20261228-124017/`); host test kept only `main.tex`, `references.bib`, `main.pdf` (+ Bangla `xelatex` OK)
- [x] **TeXstudio Removed:** Confirmed absent via `dpkg-query` — using **Antigravity IDE (`LaTeX Workshop`)** exclusively
- [x] **Complete Report Generated:** `docs/HELLSKITCHEN_COMPLETE_REPORT.md`
- [ ] **Recommended Final Step:** Reboot once (for `iwlmvm.power_scheme=1`), then create a fresh portable archive (`scripts/20-backup.sh --apply`) and copy it off-disk (current latest `portable-20261227-040718.tar.gz` predates Phases 19H, 21, social PWAs, Chrome, Wi-Fi drop-ins, and Phase 22 LaTeX)
