# Baseline Configuration Backup Report

**Backup Timestamp:** `2026-12-26 21:36:20 +06:00`  
**Location:** `/home/mahdi/Ubuntu-Setup/backups/baseline-20261226-213620/`  
**Checksum Status:** **14 / 14 files PASSED** (`sha256sum -c SHA256SUMS`)  
**Existing Backups Overwritten:** None (`backups/` was empty)  
**Secrets / Credentials Collected:** None (strictly excluded)

---

## 1. Captured Artifacts (Verified Inside Sandbox)

| File | Items / Size | Checksum | Notes |
| :--- | :--- | :--- | :--- |
| `apt-manual-packages.txt` | 46 packages (624 B) | OK | `apt-mark showmanual` |
| `dpkg-installed-all.txt` | 1,618 packages (63 KB) | OK | Full installed Debian package + version + arch manifest |
| `apt-ubuntu.sources` | 398 B | OK | Ubuntu 26.04 `resolute` APT sources |
| `apt-antigravity-app.list` | 158 B | OK | Signed Antigravity APT repo |
| `snap-packages-filenames.txt` | 13 snaps (564 B) | OK | Read from `/var/lib/snapd/snaps/*.snap` (socket unavailable) |
| `gnome-system-extensions.txt` | 7 extensions (200 B) | OK | System-bundled extensions in `/usr/share/gnome-shell/extensions/` |
| `wayland-sessions.txt` | 1 entry (15 B) | OK | `ubuntu.desktop` |
| `ufw.conf.bak` | 312 B | OK | Baseline `/etc/ufw/ufw.conf` (`ENABLED=no`) |
| `20auto-upgrades.bak` | 80 B | OK | Baseline unattended-upgrades schedule |
| `alsa-base.conf.bak` | 2.5 KB | OK | Stock `/etc/modprobe.d/alsa-base.conf` |
| `capture-user-dconf.sh` | 2.2 KB (`+x`) | OK | Ready-to-run host helper (NOT executed) |
| `MISSING_IN_SANDBOX.txt` | 982 B | OK | Explicit log of sandbox-isolated user configs |
| `RESTORE_INSTRUCTIONS.txt` | 1.8 KB | OK | Exact targeted restore steps |
| `MANIFEST.txt` | 391 B | OK | Scope summary & line counts |

---

## 2. Items Not Accessible Inside Sandbox (**Unverified / Pending Host Capture**)

Per strict sandbox compliance (no bypass performed), the following live user-session artifacts were **not mounted or accessible** in this execution environment:

- **Targeted `dconf` exports:** `~/.config/dconf/user` and the user D-Bus session were unavailable inside the sandbox:
  - `/org/gnome/desktop/interface/`, `/org/gnome/desktop/wm/preferences/`, `/org/gnome/desktop/wm/keybindings/`
  - `/org/gnome/desktop/background/`, `/org/gnome/desktop/input-sources/`, `/org/gnome/desktop/peripherals/`, `/org/gnome/desktop/sound/`
  - `/org/gnome/mutter/keybindings/`, `/org/gnome/shell/keybindings/`
  - `/org/gnome/shell/extensions/` & `/org/gnome/shell/extensions/dash-to-dock/`
  - `/org/gnome/settings-daemon/plugins/media-keys/`
  - `/org/gnome/Ptyxis/`
- **Monitor config:** `~/.config/monitors.xml` (not mounted in sandbox)
- **Live enabled extension list:** `gnome-extensions list --enabled` (requires GNOME Shell D-Bus)
- **Live Snap version table:** `snap list` (`snapd` socket unreachable in sandbox; `.snap` filenames recorded instead)

---

## 3. Completing the Host User-Session Backup (Requires User Execution)

Run the prepared read-only helper in your regular terminal (no `sudo` required; refuses to overwrite existing directories; auto-verifies SHA-256 checksums):

```bash
/home/mahdi/Ubuntu-Setup/backups/baseline-20261226-213620/capture-user-dconf.sh
```

This creates a new timestamped folder `/home/mahdi/Ubuntu-Setup/backups/user-session-<YYYYMMDD-HHMMSS>/` containing every targeted `dconf` `.ini` dump, `monitors.xml` (if present), `gnome-extensions-enabled.txt`, `snap-list.txt`, and verified `SHA256SUMS`.

---

## 4. Verification & Restoration Summary

Always verify checksums before restoring:
```bash
cd /home/mahdi/Ubuntu-Setup/backups/baseline-20261226-213620
sha256sum -c SHA256SUMS
```

Full step-by-step restore commands are stored in `backups/baseline-20261226-213620/RESTORE_INSTRUCTIONS.txt` and [ROLLBACK.md](file:///home/mahdi/Ubuntu-Setup/ROLLBACK.md).
