# Application Title Bars & Window Controls — HellsKitchen OS

**Phase 19A Layout Preserved:** `:minimize,maximize,close` (right side)  
**Traffic-Light Palette Preserved:** Minimize `#FEBC2E` · Maximize/Restore `#28C840` · Close `#FF5F57`  
**Policy:** Zero binary patching, zero Electron ASAR edits, zero script injection, zero `--no-sandbox` or undocumented flags.

---

## 1. Phase 19A CSS Hitbox, Drag, Resize & Close Safety Analysis

Audited [gtk3.css](file:///home/mahdi/Ubuntu-Setup/configs/window-controls/gtk3.css) and [gtk4.css](file:///home/mahdi/Ubuntu-Setup/configs/window-controls/gtk4.css):

| Property | GTK4 / Libadwaita (`gtk4.css`) | GTK3 (`gtk3.css`) | Safe? |
| :--- | :--- | :--- | :---: |
| Visible circle diameter | `14×14px` on `> image` | `14×14px` padding-box | Yes |
| Clickable hitbox | `24×24px` (`min-width`/`min-height` on `button`) | `22×22px` (`14px` + `4px` transparent border) | Yes |
| Headerbar height impact | None (no vertical padding added) | None | Yes |
| Drag handle / resize borders | Untouched | Untouched | Yes |
| Maximize / restore / close actions | Untouched (native GNOME signals) | Untouched (native GNOME signals) | Yes |
| Tab close / dialog / toolbar buttons | Untouched (`windowcontrols > button.*` only) | Untouched (`headerbar/.titlebar button.titlebutton.*` only) | Yes |
| Keyboard focus indicator | `2px solid #64A8FF` (`:focus-visible`) | `2px solid #64A8FF` (`:focus`) | Yes |

*Live verification note:* [19-window-diagnostics.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-window-diagnostics.sh) checks `journalctl --user` for any GTK CSS parser warnings (e.g., `-gtk-icon-transform` in GTK3).

---

## 2. Per-Application Title Bar Support (11 Requested Apps)

Legend:
- **Native OK** — Uses GNOME system titlebar + Phase 19A coloured buttons cleanly
- **Official Option** — Has a supported built-in setting to switch to system window decorations (gives right-side GNOME position & GTK3/4 frame where supported; may add a slim titlebar row)
- **Custom / Unsupported** — Draws its own titlebar; does not adopt GNOME GTK CSS without unsupported hacks (kept honest & untouched)

| # | Application | Version / Location | Default Titlebar | Official System Titlebar Option | Verdict |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | **Brave Browser** | `1.101.68` (APT / Chromium) | Custom Chromium CSD | **Settings → Appearance → Use system title bar and borders** *(ON)* | **Official Option** *(adds slim native frame; may use Mutter/GTK frame)* |
| 2 | **ChatGPT Desktop** | `26.1218.51550` (Electron/Chromium) | Custom Electron frame | None guaranteed in UI; check app Settings → Appearance if exposed | **Custom / Unsupported** *(do not patch)* |
| 3 | **Antigravity App** | `2.43.1` (`/opt/Antigravity/`, Electron) | Custom Electron frame | Check Settings for **`window.titleBarStyle`** (`native`) if exposed | **Custom / Verify** *(do not patch ASAR)* |
| 4 | **Antigravity IDE** | `~/.local/opt/antigravity-ide/` (Electron) | Custom VS Code-style bar | Official user setting: `"window.titleBarStyle": "native"` in `settings.json` (reload IDE afterward) | **Official Option** *(requires reload; test visually)* |
| 5 | **Obsidian** | `1.16.2` (Electron) | Hidden/custom frame | **Settings → Appearance → Window frame style → Native frame** (relaunch Obsidian) | **Official Option** *(cleanest option for Obsidian)* |
| 6 | **Firefox** | `1:1snap1-0ubuntu9.1` (GTK3 CSD Snap) | GTK3 CSD (follows `button-layout`) | **Right-click toolbar → Customize Toolbar → Title Bar** (checkbox bottom-left) | **Official Option / Verify** *(Snap confinement may ignore `~/.config/gtk-3.0/gtk.css` unless Title Bar enabled)* |
| 7 | **Telegram Desktop** | `~/.local/opt/telegram/` (Qt) | Custom Qt frame | **Settings → Advanced → Use system window frame** (restart Telegram) | **Official Option** *(enables GNOME frame)* |
| 8 | **ONLYOFFICE Desktop Editors** | `10.0.0-169` (Qt / CEF) | Custom office ribbon bar | None (integrated ribbon tabs) | **Custom / Unsupported** *(expected for office suites)* |
| 9 | **VLC Media Player** | `3.0.23-1` (Qt5) | Uses GNOME/Mutter server-side frame | Already uses system frame (no change needed!) | **Native Position OK** *(verify colors visually under Mutter/GTK3)* |
| 10 | **Gemini Web App** | Brave PWA (`hellskitchen-gemini.desktop`) | Inherits Brave PWA frame | Inherits Brave's **Use system title bar and borders** setting | **Follows Brave** *(no separate toggle)* |
| 11 | **WhatsApp Web App** | Brave PWA (`hellskitchen-whatsapp.desktop`) | Inherits Brave PWA frame | Inherits Brave's **Use system title bar and borders** setting | **Follows Brave** *(no separate toggle)* |

> **Recommendation on visual tradeoffs:** Enabling native system titlebars in Brave, Antigravity IDE, Obsidian, or Telegram adds a small header bar strip (`~32–36px`) above the app's own tabs/toolbar. On `eDP-1` at `125%` (`864px` logical height), vertical space matters — test **one app at a time** and keep custom titlebars wherever you prefer more coding/reading height.
