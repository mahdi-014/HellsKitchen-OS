# Application Grid Organization — HellsKitchen OS

Before/after plan based on the **37 visible system/snap `.desktop` files** audited inside `/usr/share/applications/` and `/var/lib/snapd/desktop/applications/` (plus user-level launchers detected dynamically at host runtime).

---

## 1. Before vs After Organization Table

| Before (Flat Grid) | After (Native GNOME 50 Folders) | Included Desktop IDs (when installed) |
| :--- | :--- | :--- |
| Scattered across 2–3 pages | **Development** | `antigravity-ide.desktop` *(Dock)*, `org.gnome.Ptyxis.desktop` *(Dock)*, `org.gnome.TextEditor.desktop`, `org.gnome.Sysprof.desktop`, `vim.desktop`, `info.desktop` |
| Scattered | **AI Workspace** *(created only if ≥2 visible non-Dock apps!)* | `chatgpt.desktop` *(Dock)*, `hellskitchen-gemini.desktop` *(Dock)*, `antigravity-app.desktop` *(Dock)* |
| Scattered | **Productivity** | `onlyoffice-desktopeditors.desktop`, `md.obsidian.Obsidian.desktop`, `org.gnome.Calculator.desktop`, `org.gnome.Papers.desktop`, `org.gnome.Loupe.desktop` |
| Scattered | **Communication** | `hellskitchen-whatsapp.desktop`, `telegram-desktop.desktop`, `org.localsend.localsend_app.desktop` |
| Scattered | **Utilities** | `org.gnome.clocks.desktop`, `org.gnome.Characters.desktop`, `org.gnome.Yelp.desktop`, `org.gnome.font-viewer.desktop` |
| Scattered | **System** | `org.gnome.Settings.desktop` *(Dock)*, `net.nokyan.Resources.desktop`, `firmware-updater_firmware-updater.desktop`, `desktop-security-center_desktop-security-center.desktop`, `update-manager.desktop`, `timeshift-gtk.desktop`, `com.mattjakeman.ExtensionManager.desktop`, `btop.desktop`, `org.gnome.baobab.desktop`, `org.gnome.DiskUtility.desktop`, `org.gnome.Logs.desktop`, `org.gnome.seahorse.Application.desktop`, `nm-connection-editor.desktop`, `org.freedesktop.IBus.Setup.desktop`, `gnome-language-selector.desktop` |
| Scattered | **Standalone (Unfoldered)** | `org.gnome.Nautilus.desktop` *(Files, Dock)*, `brave-browser.desktop` *(Dock)*, `firefox_firefox.desktop`, `vlc.desktop`, `snap-store_snap-store.desktop` *(App Center)* |

> **Why `AI Workspace` may skip on your live host:** If **ChatGPT**, **Gemini**, and **Antigravity App** are all pinned to your Dock, GNOME natively hides Dock favorites from the app grid — so creating `AI Workspace` would yield an empty folder. [19-app-grid.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-app-grid.sh) detects live favorites and skips any folder with `< 2` visible non-Dock apps automatically.

---

## 2. Preserved Icons & Themes
- Icon theme: **`Papirus-Dark`** (preserved untouched — no macOS icon packs, no GTK theme overrides).
- Existing recognizable icons preserved untouched: **Brave**, **ChatGPT**, **Antigravity App**, **Antigravity IDE**, **Telegram**, **Obsidian**, **ONLYOFFICE**, **VLC**.
- Only **WhatsApp** (`hellskitchen-whatsapp`) and **Google Gemini** (`hellskitchen-gemini`) receive corrected unique XDG icons.
- **No duplicate folder membership**, simple English names, zero emoji.
- **Manual reordering:** GNOME 50 stores `app-picker-layout` dynamically; use manual drag-and-drop inside `Super+A` for any custom page/icon arrangement.
