# Backup, Restoration & Rollback Guide — HellsKitchen OS *(Updated)*

> **Golden Rule:** Never change drivers, security settings, or desktop appearance without a verified backup & recovery point first.

---

## 1. Current Verified Backup Inventory

| Backup | Location | Status |
| :--- | :--- | :--- |
| **Baseline System/Manifest Backup** | `backups/baseline-20261226-213620/` | ✅ **Verified `14/14` SHA-256 OK** (46 manual APT, 1,618 dpkg, 13 snap filenames, 7 system extensions, APT sources, `ufw.conf`, `20auto-upgrades`, `alsa-base.conf`) |
| **Live User-Session `dconf` Backup** | `backups/user-session-<TIMESTAMP>/` | ⏳ **Pending host run** — run `backups/baseline-20261226-213620/capture-user-dconf.sh` |
| **Timeshift `RSYNC` Snapshot** | `/timeshift/snapshots/` (`HellsKitchen-Clean-Baseline`) | ⏳ **Pending approval & install** (`ext4`, `/dev/sda2`, 431G free) |

*(No audio rollback section is active because audio modifications are permanently cancelled — existing audio remains untouched.)*

---

## 2. Phase Rollback Reference

| Change Area | Rollback Command / Procedure |
| :--- | :--- |
| **Timeshift Snapshot (Full OS)** | `sudo timeshift --list` → `sudo timeshift --restore` (or boot Ubuntu 26.04 Live USB if unbootable) |
| **Intel VA-API & GPU Tools** | `sudo apt purge -y intel-media-va-driver-non-free vainfo mesa-utils vulkan-tools` |
| **UFW Firewall** *(when enabled later)* | `sudo ufw disable` |
| **Fonts (`Inter` / `JetBrains Mono`)** | `sudo apt remove fonts-inter fonts-jetbrains-mono` + remove user font dir + `fc-cache -f` |
| **GNOME Desktop & Window Controls** | Restore targeted `.ini` dumps via `dconf load` from `backups/user-session-<TIMESTAMP>/dconf/` |
| **Broken GNOME Extension** | `gnome-extensions disable <id>` — or from TTY (`Ctrl+Alt+F3`): `gsettings set org.gnome.shell disable-user-extensions true` |
| **Zsh / Terminal** | `chsh -s /bin/bash` + restore original `~/.bashrc` |
| **Kernel Boot Issue** | Hold `Shift`/`Esc` at boot → GRUB **Advanced options** → select previous working kernel (`7.0.0-30-generic`) |

---

## 3. Exact `dconf` Restore Commands *(After Host Capture)*

```bash
cd /home/mahdi/Ubuntu-Setup/backups/baseline-20261226-213620
sha256sum -c SHA256SUMS

# For user-session backup once created:
cd /home/mahdi/Ubuntu-Setup/backups/user-session-<TIMESTAMP>
sha256sum -c SHA256SUMS
cd dconf
dconf load /org/gnome/desktop/interface/ < desktop-interface.ini
dconf load /org/gnome/desktop/wm/preferences/ < wm-preferences.ini
dconf load /org/gnome/desktop/wm/keybindings/ < wm-keybindings.ini
dconf load /org/gnome/desktop/background/ < desktop-background.ini
dconf load /org/gnome/desktop/input-sources/ < input-sources.ini
dconf load /org/gnome/desktop/peripherals/ < peripherals.ini
dconf load /org/gnome/desktop/sound/ < desktop-sound.ini
dconf load /org/gnome/mutter/keybindings/ < mutter-keybindings.ini
dconf load /org/gnome/shell/keybindings/ < shell-keybindings.ini
dconf load /org/gnome/shell/extensions/ < shell-extensions-all.ini
dconf load /org/gnome/shell/extensions/dash-to-dock/ < ubuntu-dock.ini
dconf load /org/gnome/settings-daemon/plugins/media-keys/ < media-keys.ini
dconf load /org/gnome/Ptyxis/ < ptyxis-terminal.ini
```

---

## 4. Same-Disk Snapshot Reminder

Timeshift snapshots on `/dev/sda2` protect against **bad updates, broken themes, and config mistakes**, but **not** SSD hardware failure. Periodically copy `/home/mahdi/Ubuntu-Setup/backups/` and academic/project code to GitHub or an external drive.
