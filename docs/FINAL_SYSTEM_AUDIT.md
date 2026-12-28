# Final System Audit & Project Reconciliation — Phase 19E

**Date:** 2026-12-27  
**System:** Walton Tamarind EX7 Pro · `i7-10510U` (4C/8T) · Intel UHD Comet Lake GT2 · `16 GB` class (`14.81 GiB` usable) · `512 GB` SATA SSD · Ubuntu `26.04.1 LTS` · GNOME Shell `50.1` · Wayland  
**Pre-Phase-20 Gate:** Read-only audit complete inside sandbox; host check via [19-final-audit.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-final-audit.sh) recommended before cleanup or Phase 20.

---

## 1. Phase-by-Phase Reconciliation (01 → 19D)

### A. Completed & Host-Verified
| Phase | Key Verified Result |
| :--- | :--- |
| **01** — System Audit | Complete hardware/OS/security baseline (`SYSTEM_REPORT.md`, `HARDWARE_REPORT.md`) |
| **Backups** | `baseline-20261226-213620` (`14/14` SHA-256), `user-session-20261226-220719` (`17/17` SHA-256), Timeshift `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`, `RSYNC`) |
| **Graphics** | `intel-media-va-driver-non-free 26.1.2+ds1-1` (`iHD`, OpenGL, Vulkan, H.264/HEVC/VP9 decode) |
| **08** — Native Desktop | `PASS=35 FAIL=0 WARN=0` + Graphite Blue wallpaper *(window button side later updated in 19A/19A.4)* |
| **09** — Visual Assets & Glass | `PASS=27 FAIL=0 WARN=0` (`Papirus-Dark`, `Bibata-Modern-Ice 24px`, Dock `42px`, Blur my Shell v81 static blur `+2.2 MiB` RSS) |
| **10** — Keyboard Productivity | `PASS=17 FAIL=0 WARN=1` (`Super+Q` skipped for dock overlay; `Alt+F4` close) |
| **11** — Developer Terminal | `PASS=22 FAIL=0 WARN=0` (`Ptyxis 50.1`, `Zsh 5.9` `69.1 ms`, `Bash 28.2 ms` kept as `$SHELL`, `Starship 1.22.1`) |
| **12** — Git & GitHub | `PASS=44 FAIL=0 WARN=0` (`git 2.53.0`, `gh 2.46.0-4`, HTTPS keyring auth, `~/Development/*`) |
| **14** — AI Apps & Obscura | `PASS=25 FAIL=0 WARN=0` (`antigravity-app 2.43.1`, `brave-browser 1.101.68`, `chatgpt`, `obscura`, `~/AI-Workspace/`) |
| **15** — Daily Apps | `PASS=9 FAIL=0 WARN=1` (`onlyoffice`, `obsidian` + vault, `vlc`, `gnome-sushi`, `localsend`, `telegram`) |
| **18 / 18B** — Firewall & Security | UFW enabled (`PASS=6 FAIL=0 WARN=0`, deny in / allow out / routed disabled / log low); AppArmor `242` loaded / `161` enforcing; UDP `3702` = legitimate `wsdd` |
| **17A / 17B** — Performance | `PASS=14 FAIL=0 WARN=0` · Idle CPU **`0.30%`** (120s) · `11.57 GiB` avail · `47→36°C` · PSI `0.00` · Battery `70.08%` (`6.07 W` avg) · Boot `22.367s` |
| **16** — Minimal Bangla | `PASS=13 FAIL=0 WARN=0` (`ibus-avro` configured, `Noto Sans/Serif Bengali` ready) |
| **19A.4** — IDE Sandbox & Native Controls | `PASS=18 FAIL=0 WARN=0` — `/opt/antigravity-ide` + AppArmor `userns` + `chrome-sandbox 0755`, IDE launch confirmed, `antigravity-app` preserved, **native right-side `:minimize,maximize,close` approved** (traffic-light CSS removed) |
| **19B.2** — Native Brave PWAs | `PASS=10 FAIL=0 WARN=2` — WhatsApp & Gemini PWAs integrated, 1 visible launcher each, old launchers hidden (`NoDisplay=true`) |
| **19C** — Nautilus & Workspace | `PASS=22 FAIL=0 WARN=0` — 5 new bookmarks added (10 total, zero duplicates), list-view preserved |
| **19D** — Touchpad & Input | `PASS=10 FAIL=0 WARN=0` — `FTCS1000` clickpad (`fingers`, `adaptive`, `natural-scroll=true`, `speed=0.0`, DWT `true`), external mouse preserved |

### B. Configured — Manual Interactive Verification Still Pending
- **Bangla GUI typing test** (Phase 16) across ChatGPT, Antigravity, Brave, ONLYOFFICE, Obsidian, Ptyxis.
- **Independent runtime Dock grouping** for WhatsApp & Gemini Brave PWAs (Phase 19B.2).
- **Physical touchpad multitouch gestures** (Phase 19D — 2-finger click/scroll, 3-finger Overview/workspaces, typing palm rejection).
- **LocalSend LAN file transfer test** (may require optional trusted-LAN `53317` rule if blocked by UFW).
- **GNOME Shell `50.1` A/B rendering test (`test0–test4`)** — `stage views` / `size change accounting` / `scale-x/y = inf` log noise noted; run [19-animation-test.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh) only if flicker persists.

### C. Intentionally Deferred / Cancelled
- **Phase 13 — Programming Environment:** `DEFERRED — ON-DEMAND INSTALLATION` (scripts & 9 templates preserved).
- **Clipboard Indicator extension:** Skipped by user — deferred.
- **Audio troubleshooting:** Cancelled (built-in speakers work; C-Media USB sound card preserved untouched).

### D. Unresolved Security Findings *(NOT Marked Fixed!)*
- **Intel GDS (`CVE-2022-40982`):** `gather_data_sampling: Vulnerable` (`intel-microcode 3.20260210.1ubuntu2`; keep `unattended-upgrades` active; do not disable AVX/SMT).
- **MMIO Stale Data:** `Mitigation: Clear CPU buffers; SMT vulnerable`.
- **Secure Boot:** `disabled` (`Setup Mode`) — leave untouched without Live USB recovery media.
- **Manual-update apps:** `/opt/antigravity-ide` (tarball), `~/.local/opt/telegram/`, `~/.local/bin/obscura`.

### E. Superseded Configurations *(Do NOT Reapply!)*
- Catppuccin Mocha palette → **Graphite Focus + Blue Glass**
- Left-side window controls (`close,minimize,maximize:`) → **Right-side native `:minimize,maximize,close`**
- Custom traffic-light GTK3/GTK4 CSS → **Removed** (native controls finalized)
- Mandatory `125%` laptop scaling check → **User-managed display scaling**
- `dash-to-dock.click-action = 'focus-or-appspread'` → **`'minimize-or-previews'`**
- `mutter.center-new-windows = true` → **`false`** (smart placement)
- `tiling-assistant.tiling-popup-all-workspace = true` → **`false`**
- `hellskitchen-{whatsapp,gemini}.desktop` (`--app=` URL mode) → **Native Brave `--app-id=` PWAs** (old hidden `NoDisplay=true`)
- `~/.local/opt/antigravity-ide` → **`/opt/antigravity-ide`** (root-owned, AppArmor `userns`, `chrome-sandbox 0755`)

### F. Obsolete / Potentially Conflicting Scripts Flagged
| Script | Risk if Re-run Today | Status |
| :--- | :--- | :--- |
| `scripts/14-antigravity-ide-install.sh` | Extracts into old `~/.local/opt/antigravity-ide` (triggers sandbox crash!) | **Superseded by `19-ide-repair.sh`** |
| `scripts/14-antigravity-ide-fix.sh` | Points launcher & shortcut back to old `~/.local/opt/antigravity-ide` | **Superseded by `19-ide-repair.sh`** |
| `scripts/14-ai-dock.sh` / `14-ai-shortcuts.sh` / `15-shortcuts.sh` | Reference legacy `hellskitchen-{gemini,whatsapp}.desktop` IDs | **Superseded by `19-webapp-integration.sh`** |
| `scripts/19-window-controls.sh` | Re-applies traffic-light GTK CSS (removed in 19A.4!) | **Superseded** (keep for history/rollback reference only) |
| `scripts/08-desktop-native.sh` | Safe — already preserves Phase 19A.4 `:minimize,maximize,close` override | Guarded ✅ |
| `scripts/14-gemini-setup.sh` / `15-whatsapp-setup.sh` | Safe — duplicate guards skip if native Brave PWAs exist | Guarded ✅ |

---

## 2. Live Sandbox Snapshot (Verified Read-Only)
- **APT:** `74` manual packages; `apt-get -s autoremove` lists `libflashrom1`, `libftdi1-2`, `libjcat1` — **all 3 are reverse-dependencies of `fwupd` / `libfwupd3`** → **KEEP (do NOT autoremove!)**.
- **Third-party signed APT repos:** `antigravity-app.list`, `brave-browser-release.sources`, `chatgpt.sources`.
- **Storage:** APT cache `241M` · Snap store `1.7G` (`17` `.snap` files) · Journal `17M` · `backups/` `452K` · `logs/` `144K`.
- **Memory / PSI:** `8.6 GiB` available · `152 KiB` swap · PSI `0.00`/`0.00` (memory & I/O).
- **AppArmor profiles:** `/etc/apparmor.d/antigravity-app` & `/etc/apparmor.d/antigravity-ide`.

---

## 3. Host Audit Command (No `sudo`)
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-final-audit.sh
```
*(Run inside your active GNOME Wayland session before deciding any cleanup or starting Phase 20.)*
