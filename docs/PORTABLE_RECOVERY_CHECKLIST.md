# Portable Recovery Checklist — Phase 20B

## Creating & Verifying the Complete Self-Contained Archive (Host, No `sudo`)

```bash
# 1. Preview what will be bundled (read-only)
/home/mahdi/Ubuntu-Setup/scripts/20-backup.sh --dry-run

# 2. Create NEW timestamped 0700/0600 self-contained archive (preserves old 20261227-035251!)
/home/mahdi/Ubuntu-Setup/scripts/20-backup.sh --apply

# 3. Verify integrity + safety + privacy + component completeness + recovery dependencies
/home/mahdi/Ubuntu-Setup/scripts/20-backup-verify.sh ~/Ubuntu-Setup/backups/portable-<NEW-STAMP>.tar.gz

# 4. Confirm both existing Timeshift snapshots remain intact (do NOT create new ones!)
sudo timeshift --list
```

## Required Component Checklist (Checked Automatically by `20-backup-verify.sh`)
- [ ] `manifest.json` (schema v2) & `START-HERE.md`
- [ ] `assets/wallpapers/wallpaper.<ext>` (valid non-empty PNG/JPEG/WebP/SVG)
- [ ] `configs/hellskitchen.zsh` + `configs/zshrc-managed-block.zsh`
- [ ] `configs/starship.toml` + `configs/ptyxis-palettes/hellskitchen-graphite.palette`
- [ ] `configs/git/gitignore_global` + `configs/git/templates/` + `configs/gitconfig.sanitized`
- [ ] `inventories/brave-pwas.json` + `inventories/apt-manual.txt`
- [ ] `dconf/background.ini`, `dconf/shell-favorites.ini`, `dconf/shell-keybindings.ini`, `dconf/wm-keybindings.ini`, `dconf/dash-to-dock.ini`
- [ ] `recovery/setup.sh` (executable) + all declared modules + manifests + `scripts/20-*.sh`
- [ ] All 7 guides inside `docs/` + `README.md`
- [ ] Zero forbidden credentials, zero superseded traffic-light CSS, zero obsolete URL-mode launchers
- [ ] Permissions: `0700` dir, `0600` `.tar.gz` & `.sha256`

## Standalone Test Check (Optional Verification on Host)
```bash
TMP="$(mktemp -d)"
tar -xzf ~/Ubuntu-Setup/backups/portable-<NEW-STAMP>.tar.gz -C "$TMP"
(cd "$TMP"/portable-* && ./recovery/setup.sh --audit && ./recovery/setup.sh --dry-run)
rm -rf "$TMP"
```

*Stopping cleanly before cleanup or external uploads.*


---

## Phase 20B.3 — Standalone Test From Newly Extracted Host Archive (No `sudo`)

```bash
# 1. Create NEW host archive (preserves 035251, 035948, 040308!)
/home/mahdi/Ubuntu-Setup/scripts/20-backup.sh --apply

# 2. Verify host archive (strict mode — no --allow-offline-dconf!)
/home/mahdi/Ubuntu-Setup/scripts/20-backup-verify.sh ~/Ubuntu-Setup/backups/portable-<NEW-STAMP>.tar.gz

# 3. Extract OUTSIDE repo & run the BUNDLED standalone test suite in total isolation
TMP="$(mktemp -d)"
THOME="$(mktemp -d)"
tar -xzf ~/Ubuntu-Setup/backups/portable-<NEW-STAMP>.tar.gz -C "$TMP"
(
  cd "$TMP"/portable-* && \
  env -u DBUS_SESSION_BUS_ADDRESS -u WAYLAND_DISPLAY -u DISPLAY -u XDG_RUNTIME_DIR \
    HOME="$THOME" USER="testuser" \
    XDG_CONFIG_HOME="$THOME/.config" XDG_DATA_HOME="$THOME/.local/share" XDG_CACHE_HOME="$THOME/.cache" \
    GSETTINGS_BACKEND=memory \
    ./recovery/tests/test-recovery.sh
)
rm -rf "$TMP" "$THOME"
```

*Note: Standalone simulation validates portability and isolation — NOT a real fresh-Ubuntu reinstall on blank hardware.*
