# Phase 15 Implementation — Essential Daily Applications

**Date:** 2026-12-27 (+06:00)  
**Prerequisite Recorded:** Phase 14 passed (**`PASS: 25 / FAIL: 0 / WARN: 0`**).  
**Authorized Set (8 exact apps):** ONLYOFFICE Desktop Editors, Obsidian, VLC, LocalSend, WhatsApp Web App, Telegram Desktop, GNOME Sushi, Clipboard Indicator.

> [!IMPORTANT]
> **Honest Execution Boundary:** Zero packages installed, zero downloads performed, zero firewall/audio/dock/theme changes made inside the sandbox. All 12 scripts were created, syntax-checked (`bash -n`), and dry-run verified.

---

## 1. Existing Application Audit
- **No duplicates found** across APT, Snap, Flatpak (`not installed`), AppImage, or `.desktop` files for any of the 8 requested apps.
- **No LibreOffice or other office suite** installed.
- **Bengali font verified ready:** `NotoSansBengali-Regular.ttf`.
- **Architecture:** `x86_64` (`amd64`).

## 2. Official Sources, Compatibility & Disk Estimates
| App | Source | Method | Ubuntu 26.04 x64 | Est. Disk | Autostart / BG |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **ONLYOFFICE Desktop Editors** | https://www.onlyoffice.com/download-desktop | Official `amd64` `.deb` | Compatible | ~1.0–1.5 GB | None |
| **Obsidian** | https://obsidian.md/download | Official `amd64` `.deb` | Compatible | ~250–350 MB | None |
| **VLC** | Official Ubuntu APT | `vlc 3.0.23-1` (`resolute`) | ✅ Verified (`62` pkgs, `0` remv) | ~150–200 MB | None |
| **GNOME Sushi** | Official Ubuntu APT | `gnome-sushi 50.0-0ubuntu0.1` | ✅ Exact GNOME 50 match (`14` pkgs, `0` remv) | ~20–40 MB | On-demand D-Bus preview |
| **LocalSend** | https://localsend.org/download | Official `amd64` `.deb` | Compatible | ~60–100 MB | OFF by default (confirm receive!) |
| **WhatsApp Web App** | https://web.whatsapp.com/ | Brave `--app=` launcher | Compatible via Brave | <1 MB | None |
| **Telegram Desktop** | https://desktop.telegram.org/ | Official Linux x64 `.tar.xz` → `~/.local/opt/telegram` *(not in Ubuntu 26.04 APT)* | Compatible | ~120–180 MB | Disable if prompted |
| **Clipboard Indicator** | https://extensions.gnome.org/extension/779/clipboard-indicator/ | Extension Manager (`clipboard-indicator@tudmotu.com`) | ✅ v71+ supports **GNOME 50** | <1 MB | Shell extension (RAM-only cfg) |

**Combined APT Simulation (`vlc` + `gnome-sushi`):** `0 upgraded, 76 newly installed, 0 to remove`.

## 3. Shortcut Conflict Audit
| Shortcut | Action | Status |
| :--- | :--- | :--- |
| `Super + Shift + O` | Obsidian | ✅ Free |
| `Super + Shift + W` | WhatsApp Web App | ✅ Free |
| `Super + Shift + T` | Telegram Desktop | ✅ Free |
| `Super + Shift + L` | LocalSend | ✅ Free |
| **`Super + V`** | Clipboard History | ⚠️ **CONFLICT with `org.gnome.shell.keybindings.toggle-message-tray`!** → **Safely skipped!** Recommend **`Super + Shift + V`** (or `Ctrl + Alt + V`). |

## 4. Generated Scripts (`scripts/`, all `bash -n` OK)
- [15-app-audit.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-app-audit.sh)
- [15-office-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-office-install.sh)
- [15-obsidian-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-obsidian-install.sh)
- [15-obsidian-vault.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-obsidian-vault.sh)
- [15-vlc-sushi-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-vlc-sushi-install.sh)
- [15-localsend-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-localsend-install.sh)
- [15-whatsapp-setup.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-whatsapp-setup.sh)
- [15-telegram-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-telegram-install.sh)
- [15-clipboard-setup.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-clipboard-setup.sh)
- [15-shortcuts.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-shortcuts.sh)
- [15-app-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-app-verify.sh)
- [15-app-rollback.sh](file:///home/mahdi/Ubuntu-Setup/scripts/15-app-rollback.sh)

## 5. Exact Host Terminal Commands
```bash
# 1. APT apps: VLC + GNOME Sushi (interactive sudo)
/home/mahdi/Ubuntu-Setup/scripts/15-vlc-sushi-install.sh

# 2. Download official .deb / .tar.xz files from the links above, then run:
/home/mahdi/Ubuntu-Setup/scripts/15-office-install.sh ~/Downloads/onlyoffice-desktopeditors_amd64.deb
/home/mahdi/Ubuntu-Setup/scripts/15-obsidian-install.sh ~/Downloads/obsidian_*_amd64.deb
/home/mahdi/Ubuntu-Setup/scripts/15-localsend-install.sh ~/Downloads/LocalSend-*.deb
/home/mahdi/Ubuntu-Setup/scripts/15-telegram-install.sh ~/Downloads/tsetup.*.tar.xz

# 3. Create Obsidian vault & WhatsApp Brave launcher (NO sudo)
/home/mahdi/Ubuntu-Setup/scripts/15-obsidian-vault.sh
/home/mahdi/Ubuntu-Setup/scripts/15-whatsapp-setup.sh

# 4. Install "Clipboard Indicator" (Tudmotu) via Extension Manager, then:
/home/mahdi/Ubuntu-Setup/scripts/15-clipboard-setup.sh

# 5. Register conflict-free shortcuts & verify everything (NO sudo)
/home/mahdi/Ubuntu-Setup/scripts/15-shortcuts.sh
/home/mahdi/Ubuntu-Setup/scripts/15-app-verify.sh
```

## 6. Manual Sign-In & Firewall Notes
- **WhatsApp:** Open from Applications and scan QR code manually with phone.
- **Telegram:** Sign in manually via QR/phone; disable autostart if prompted.
- **LocalSend:** Keep *Quick Save* OFF and *Autostart* OFF. Firewall **NOT modified** — port **`53317` TCP/UDP** documented in [LOCALSEND_GUIDE.md](file:///home/mahdi/Ubuntu-Setup/docs/LOCALSEND_GUIDE.md).
- **GNOME Sushi:** Select any file in Nautilus and press **`Space`** to preview.

## 7. Rollback
```bash
/home/mahdi/Ubuntu-Setup/scripts/15-app-rollback.sh
# Never deletes ~/Documents/Mahdi-Knowledge-Base/ or Telegram messages!
```

*(Stopped cleanly before the Bangla language and fonts phase. Current 8-item dock preserved untouched.)*
