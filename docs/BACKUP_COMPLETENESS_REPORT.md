# Backup Completeness Repair Report — Phase 20B

**Existing Preserved Archive:** `backups/portable-20261227-035251.tar.gz` (`32 KiB` compressed, `PASS=4 FAIL=0` integrity — **preserved untouched!**)  
**Timeshift Snapshots Preserved:** `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`) & `2026-12-27_03-53-06` (`HellsKitchen-Final-Stable`).

---

## 1. Root Cause of Every Gap Found in `portable-20261227-035251.tar.gz`

| Gap | Exact Cause | Phase 20B Fix |
| :--- | :--- | :--- |
| **`assets/wallpapers/` empty** | Repo `wallpapers/` was empty; live image is extensionless `$HOME/.config/background` | Resolves `picture-uri-dark` → `picture-uri` → `$HOME/.config/background`, detects magic bytes (PNG/JPEG/WebP/SVG), writes `assets/wallpapers/wallpaper.<ext>` + updates target user URI on restore |
| **`hellskitchen.zsh` missing** | `11-terminal-configure.sh` sourced `Ubuntu-Setup/configs/zsh/hellskitchen.zsh`, not `$HOME/.config/hellskitchen/` | Checks both paths, bundles `configs/hellskitchen.zsh` + portable `configs/zshrc-managed-block.zsh` (zero unrestricted `~/.zshrc`!) |
| **`recovery/` toolkit missing** | `20-backup.sh` did not bundle `recovery/`, helper scripts, or docs | Bundles full `recovery/`, active `scripts/20-*.sh`, 7 docs, `README.md`, and archive-root `START-HERE.md` (**standalone!**) |
| **Missing `dconf` exports** | Lacked `background`, `screensaver`, `shell-favorites`, `shell-keybindings`, `gtk3/4-filechooser` | Added all 6 targeted exports (NO unrestricted `/org/gnome/shell/` dump!) |
| **No Brave PWA metadata** | Only copied obsolete URL-mode `hellskitchen-{whatsapp,gemini}.desktop` | Removed obsolete URL-mode launchers from active backup; added `inventories/brave-pwas.json` (URLs, icons, shortcuts, Dock/folder hints, zero browser IDs/profiles!) |
| **Missing Git ignore/templates** | Copied sanitized `.gitconfig` only | Added `configs/git/gitignore_global` + `configs/git/templates/` |
| **Permissions** | Default umask used | Strict `0700` on backup dir, `0600` on `.tar.gz`, `.sha256`, and `SHA256SUMS` |
| **Verifier blind spot** | `20-backup-verify.sh` checked checksums/exclusions only | Upgraded to 6 sections (**A–F**) — **missing required components FAIL non-zero!** |

---

## 2. Old vs New Archive Comparison
Run `20-backup.sh --apply` on your host to generate a **new** timestamped archive (never overwrites `portable-20261227-035251.tar.gz`) and confirm `PASS` with zero `FAIL` via `20-backup-verify.sh`.

*Honest note: Isolated temp-`HOME` tests validate standalone toolkit execution, permissions, and missing-component failure detection — NOT a full blank-metal Ubuntu reinstall.*


---

## 3. Phase 20B.2 Update — `dconf/wm-keybindings.ini` Investigation & Schema-Aware Fix

**Archive Inspected:** `backups/portable-20261227-035948.tar.gz` (`5.5 MiB`, `PASS=34 FAIL=1 WARN=0` — **preserved untouched!**)

### Root Cause Confirmed
- `dconf/wm-keybindings.ini` was **present (`0 bytes`)** inside `portable-20261227-035948.tar.gz` — matching the baseline backup `backups/user-session-20261226-220719/dconf/wm-keybindings.ini` (`0 bytes`).
- Schema `org.gnome.desktop.wm.keybindings` exists (`84` keys). Every WM keybinding on the host uses Ubuntu `26.04.1` / GNOME `50` defaults, so `dconf dump` correctly returns empty (all custom shortcuts live in `media-keys.ini` = `2,229 B` and `shell-keybindings.ini` = `52 B`!).
- Same applied to `gtk3-filechooser.ini` (`0 B`) and `screensaver.ini` (`0 B`).

### Principled Fix (Manifest Schema v3)
- `scripts/20-backup.sh` now checks every schema with PyGI **`Gio.SettingsSchemaSource` + `Gio.Settings.get_user_value()`** and records real `dconf dump` exit codes, `schema_exists`, `explicit_override_count`, `effective_key_count`, and `defaults_only` in `manifest.json` (`dconf_exports`).
- Effective settings are exported for **reference only** into `dconf/effective/<name>.json` (never forced into explicit overrides on restore).
- `scripts/20-backup-verify.sh` accepts an empty `.ini` **only** when `schema_exists == true`, `dconf_export_ok == true`, `explicit_override_count == 0`, `defaults_only == true`, and the effective reference file is non-empty. Missing files, failed exports, missing schemas, lost overrides, or corrupted manifests **still `[FAIL]` non-zero**.


---

## 4. Phase 20B.3 Update — Standalone Recovery Portability Fix

**Triggering Host Evidence:**
- Original archive `backups/portable-20261227-040308.tar.gz` verified **`PASS=31 FAIL=0 WARN=0`** (**preserved untouched!**).
- Extracted standalone test failed **`PASS=12 FAIL=1`** (exit `1`): nested simulated backup missed `configs/hellskitchen.zsh` & `configs/ptyxis-palettes/hellskitchen-graphite.palette` (`PASS=29 FAIL=2`), and summary showed `WARN=0` despite 5 printed offline dconf warnings.

### Exact Root Causes Found
1. **Layout mismatch (repo vs extracted archive):** `20-backup.sh` and `recovery/modules/terminal.sh` only searched repo paths (`configs/zsh/hellskitchen.zsh`, `configs/ptyxis/...`, `configs/starship/...`), **not** extracted archive paths (`configs/hellskitchen.zsh`, `configs/ptyxis-palettes/...`, `configs/starship.toml`).
2. **Warning counter bug:** In `20-backup-verify.sh`, Python printed `[WARN]` lines directly to stdout and exited `0`, so Bash never incremented `WARN` (printing `WARN=0` instead of `WARN=5`).

### Fixes Applied
- `scripts/20-backup.sh`: Explicit `live-home` → `repo-config` → `archive-bundled` (ONLY when inside extracted archive, i.e., `manifest.json` present) resolution with `config_sources` tracking in `manifest.json`.
- `recovery/modules/terminal.sh`: Resolves both repo and extracted archive layouts cleanly.
- `scripts/20-backup-verify.sh`: Parses tagged `PASS|`/`WARN|`/`FAIL|` output from Python into Bash counters so summaries match printed lines **exactly**.
- `recovery/tests/test-recovery.sh`: Added full **Tests A–I** (isolated XDG + `GSETTINGS_BACKEND=memory`, SHA-256 content-hash compare, restored-`$HOME` nested backup verifying `WARN=5` & `config_sources == live-home`).

### Before / After Test Results
- **Before:** Standalone `PASS=12 FAIL=1` (exit `1`); nested `PASS=29 FAIL=2 WARN=0` (miscounted 5 warnings).
- **After (reproduced from inside newly extracted isolated archive, no D-Bus/Wayland/Display/XDG_RUNTIME_DIR, `GSETTINGS_BACKEND=memory`):** **`PASS=13 FAIL=0`**, **`STANDALONE_EXIT_CODE=0`**, nested `WARN=5` exact!
