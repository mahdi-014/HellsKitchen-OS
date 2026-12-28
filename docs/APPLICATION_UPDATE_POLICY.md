# Application Update Policy — HellsKitchen OS

## 1. Automatic / APT-Managed Applications *(Updated via `sudo apt update && sudo apt upgrade`)*
| Application | Version Seen | Source / Keyring | Update Method |
| :--- | :--- | :--- | :--- |
| **Ubuntu Base / Kernel / Microcode** | `7.0.0-56` / `3.20260210` | `ubuntu.sources` (official keyring) | Automatic (`unattended-upgrades`) |
| **Brave Browser Stable** | `1.101.68` | `brave-browser-release.sources` (HTTPS, signed) | APT upgrade |
| **ChatGPT Desktop** | `26.1218.51550` | `chatgpt.sources` (HTTPS, signed) | APT upgrade |
| **Antigravity App** | `2.43.1` | `antigravity-app.list` (HTTPS, signed) | APT upgrade |
| **VLC / GNOME Sushi** | `3.0.23` / `50.0` | Ubuntu `resolute` | APT upgrade |
| **Firefox** | Snap | Canonical Snap Store | Automatic (`snapd`) |

## 2. Manually Updated Applications *(Check Monthly!)*
| Application | Install Type | Official Update Check |
| :--- | :--- | :--- |
| **ONLYOFFICE Desktop Editors** (`10.0.0-169`) | Standalone `.deb` | https://www.onlyoffice.com/download-desktop (download & `sudo apt install ./file.deb`) |
| **Obsidian** (`1.16.2`) | Standalone `.deb` | https://obsidian.md/download (in-app notice or reinstall latest `.deb`) |
| **LocalSend** (`1.19.1+66`) | Standalone `.deb` | https://localsend.org/download (verify latest `.deb` & reinstall) |
| **Antigravity Standalone IDE** | Extracted (`~/.local/opt/antigravity-ide/`) | https://antigravity.google/download/ (check version, back up dir, replace cleanly, re-run `14-antigravity-ide-fix.sh` if needed) |
| **Telegram Desktop** | Extracted (`~/.local/opt/telegram/`) | Built-in updater (or https://desktop.telegram.org/) |
| **Obscura Headless Browser** | Single binary (`~/.local/bin/obscura`) | https://github.com/h4ckf0r0day/obscura/releases (verify SHA-256 before replacing!) |

## 3. Update Hygiene Rules
- Never run unverified `curl | sh` updaters.
- Always take or verify a recent **Timeshift** snapshot before major kernel or desktop upgrades.
- Keep `unattended-upgrades` enabled for automatic security patches.
