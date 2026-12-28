# Phase 19A — Premium Right-Side Coloured Window Controls

**Status:** Scripts & CSS prepared, syntax-checked & isolated-tested (`4/4` pass) — **pending host execution & visual confirmation**  
**Date:** 2026-12-27  
**Recorded Prior Milestone:** Phase 16 (Minimal Bangla) host verification **`PASS=13 FAIL=0 WARN=0`** *(manual Bangla GUI typing remains unconfirmed)*

> [!IMPORTANT]
> Automated tests verify syntax, CSS structure, idempotency, and rollback behavior ONLY. **Visual quality (circular rendering, hover glyphs, backdrop dimming, maximized spacing, and titlebar height) is NOT verified until you run the script on your host session and inspect the apps visually.**

---

## 1. Objective & Design Specification

Move all supported window controls from the left (`close,minimize,maximize:`) to the **right** side in macOS-inspired traffic-light order:

| Position (Left → Right) | Action | Active Color | Press Color | Backdrop (Unfocused) |
| :--- | :--- | :--- | :--- | :--- |
| 1st | **Minimize** | `#FEBC2E` (Yellow) | `#E0A21B` | `#48484A` |
| 2nd | **Maximize / Restore** | `#28C840` (Green) | `#1FAA33` | `#48484A` |
| 3rd (Rightmost) | **Close** | `#FF5F57` (Red) | `#E04A43` | `#48484A` |

- **GSettings key:** `org.gnome.desktop.wm.preferences button-layout` → `':minimize,maximize,close'`
- **Visible circle:** `14px` diameter (`border-radius: 9999px`)
- **Click target:** Comfortable native target preserved (`24×24px` in GTK4 via transparent outer button; `14px` + `4px` transparent border = `22×22px` in GTK3)
- **Titlebar height:** Unchanged (zero added vertical padding)
- **Hover:** Reveals subtle dark glyph (`rgba(17, 17, 19, 0.85)`) with `140ms` ease transition
- **Keyboard focus:** `2px solid #64A8FF` focus ring (`:focus-visible` in GTK4, `:focus` in GTK3)
- **Strict scoping:** Targets ONLY `windowcontrols > button.{minimize,maximize,close}` (GTK4) and `headerbar/.titlebar button.titlebutton.{minimize,maximize,close}` (GTK3). Never restyles tabs, dialogs, menus, toolbars, or ordinary close buttons inside app content.

---

## 2. Verified Installed Toolkit Versions

| Package | Version |
| :--- | :--- |
| `libgtk-3-0t64` | `3.24.52-0ubuntu1` |
| `libgtk-4-1` | `4.22.4+ds-0ubuntu0.2` |
| `libadwaita-1-0` | `1.9.1-0ubuntu0.2` |
| `yaru-theme-gtk` | `26.04.5.1ubuntu` |
| `gnome-shell` | `50.1-0ubuntu1.5` |
| `nautilus` | `1:50.2.2-0ubuntu0.2` |
| `ptyxis` | `50.1-1ubuntu2` |
| `gnome-control-center` | `1:50.3-0ubuntu0.3` |
| `gnome-text-editor` | `50.1-0ubuntu0.1` |
| `gnome-shell-extension-manager` | `0.6.5-1` |

---

## 3. Application Compatibility Matrix (15 Apps)

Legend:
- **A** — Native position & GTK CSS colour supported *(still requires host visual verification)*
- **B** — Position supported (when using system titlebar/CSD), colour unsupported
- **C** — Custom application title bar (ignores GNOME `button-layout` and user GTK CSS by default)
- **D** — Requires manual GUI verification on host (toolkit/mode varies or binary extracted manually)

| # | Application | Installed Version / Path | Class | Notes & Official Titlebar Option |
| :--- | :--- | :--- | :---: | :--- |
| 1 | **Nautilus / Files** | `1:50.2.2-0ubuntu0.2` (GTK4 / Libadwaita) | **A** | Uses `windowcontrols > button.{minimize,maximize,close}`. Verify visually after reopening. |
| 2 | **Ptyxis Terminal** | `50.1-1ubuntu2` (GTK4 / Libadwaita) | **A** | Uses `windowcontrols`. Verify tab close buttons remain untouched. |
| 3 | **GNOME Settings** | `1:50.3-0ubuntu0.3` (GTK4 / Libadwaita) | **A** | Native `windowcontrols`. |
| 4 | **GNOME Text Editor** | `50.1-0ubuntu0.1` (GTK4 / Libadwaita) | **A** | Native `windowcontrols`. Verify document tab close buttons remain untouched. |
| 5 | **Extension Manager** | `0.6.5-1` (GTK4 / Libadwaita) | **A** | Native `windowcontrols`. |
| 6 | **Brave Browser** | `1.101.68` (Chromium) | **C** *(opt. **B/D**)* | Uses custom Chromium CSD by default. Official toggle: **Settings → Appearance → Use system title bar and borders** (reverts to Mutter/GTK server-side frame if enabled). |
| 7 | **Firefox** | `1:1snap1-0ubuntu9.1` (GTK3 CSD Snap) | **D** | Respects `button-layout`; Snap confinement may limit `~/.config/gtk-3.0/gtk.css` visibility. Official toggle: **Customize Toolbar → Title Bar** (checkbox at bottom-left). |
| 8 | **ChatGPT Desktop** | `26.1218.51550` (Electron / Chromium) | **C / D** | Custom titlebar unless app exposes a native titlebar setting. Not patched (preserves integrity). |
| 9 | **Antigravity App** | `2.43.1` (Electron) | **C / D** | Custom titlebar (`window.titleBarStyle` if exposed in settings). Not patched. |
| 10 | **Antigravity IDE** | `~/.local/opt/antigravity-ide/` (Electron) | **C / D** | Optional official setting if desired: `"window.titleBarStyle": "native"` in user settings (changes titlebar only; do NOT patch binaries/ASAR). |
| 11 | **Obsidian** | `1.16.2` (Electron) | **C / D** | Optional official setting: **Settings → Appearance → Window frame style → Native frame** (if desired). Default hidden/custom frame ignores GNOME controls. |
| 12 | **ONLYOFFICE Desktop Editors** | `10.0.0-169` (Qt / CEF) | **C** | Draws its own custom office ribbon title bar. Ignores GTK CSS. |
| 13 | **Telegram Desktop** | `~/.local/opt/telegram/` (Qt) | **C** *(opt. **B/D**)* | Uses custom frame by default. Optional official setting: **Settings → Advanced → Use system window frame**. |
| 14 | **VLC Media Player** | `3.0.23-1` (Qt5) | **B / D** | Uses Mutter/GTK server-side frame (follows GNOME `button-layout` automatically); Qt window content unaffected. |
| 15 | **LocalSend** | `1.19.1+66` (Flutter / GTK3 wrapper) | **B / D** | Uses GTK3 window frame or custom Flutter titlebar depending on window mode; verify manually. |

> No application binaries, Snap internals, Electron ASAR archives, or `/usr/share/themes` files are modified anywhere in Phase 19A.

---

## 4. Managed Files & Safety Design

- [gtk3.css](file:///home/mahdi/Ubuntu-Setup/configs/window-controls/gtk3.css) — Strictly scoped GTK `3.24` rules (`headerbar/.titlebar button.titlebutton.*`).
- [gtk4.css](file:///home/mahdi/Ubuntu-Setup/configs/window-controls/gtk4.css) — Strictly scoped GTK `4.22` / Libadwaita `1.9` rules (`windowcontrols > button.* > image`).
- [19-window-controls.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-window-controls.sh) — Read-only preview by default; supports `--apply`, `--dry-run`, `--position-only`, `--colors-only`. Refuses root/`sudo`, validates CSS brace balance & forbids broad selectors, backs up original `button-layout` and original `gtk.css` state/symlink target, and adds an isolated `@import` block wrapped in `/* >>> HellsKitchen Phase 19A Window Controls >>> */` markers.
- [19-window-controls-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-window-controls-verify.sh) — Verifies live `button-layout`, managed CSS files, brace syntax, palette hex codes, and single managed `@import` occurrence.
- [19-window-controls-rollback.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-window-controls-rollback.sh) — Supports `--position-only`, `--colors-only`, `--all`, and `--dry-run`. Removes ONLY the managed CSS file & marker block, preserving subsequent user edits and symlinks. Restores original `button-layout` and removes only the active override pointer (keeping historical backup `.tsv` files).

### Phase 08 & Phase 09 Override Reconciliation
- [08-desktop-native.sh](file:///home/mahdi/Ubuntu-Setup/scripts/08-desktop-native.sh) checks for `backups/phase19a-position-latest.path`; if present, it **skips resetting `button-layout`** and preserves `:minimize,maximize,close`.
- [08-desktop-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/08-desktop-verify.sh) and [09-visual-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/09-visual-verify.sh) accept both `':minimize,maximize,close'` *(intentional Phase 19A override)* and `'close,minimize,maximize:'` *(original Phase 08 layout)* as `[PASS]`.
- Historical backup files in `backups/phase08-state-*.tsv` remain untouched.

---

## 5. Sandbox Test Results

Isolated temporary-`HOME` test suite (`HELLSKITCHEN_BACKUP_ROOT` redirected to `/tmp`) passed `4/4`:
1. **Dry-run & CSS validation:** `[CSS OK]` on both `gtk3.css` and `gtk4.css`.
2. **Empty `HOME` → apply → verify (`PASS=8 FAIL=0 WARN=1`) → append user edit → rollback:** Managed CSS deleted, managed-only `gtk-4.0/gtk.css` removed, post-install user rule in `gtk-3.0/gtk.css` preserved intact.
3. **Existing `gtk.css` → double apply → rollback:** Managed `@import` count remained `1` (idempotent); original user CSS preserved after rollback.
4. **Symlinked `gtk.css` → apply → rollback:** Symlink preserved on both apply and rollback; empty target file left intact (not unlinked).

`bash -n` syntax checks passed on all 3 Phase 19A scripts and all 3 updated Phase 08/09 scripts.

---

## 6. Host Execution Commands (No `sudo` Needed)

Run these in your normal Ubuntu terminal inside your active GNOME Wayland session:

```bash
# 1. Preview changes (read-only)
/home/mahdi/Ubuntu-Setup/scripts/19-window-controls.sh --dry-run

# 2. Apply right-side layout + GTK3/GTK4 traffic-light colors
/home/mahdi/Ubuntu-Setup/scripts/19-window-controls.sh --apply

# 3. Verify configuration
/home/mahdi/Ubuntu-Setup/scripts/19-window-controls-verify.sh
```

### Restart Instructions
Close and reopen running GTK apps (**Files**, **Ptyxis**, **Settings**, **Text Editor**, **Extension Manager**) to load the new user CSS. No logout or reboot is required.

*(Optional)* Verify Phase 08 & 09 still pass cleanly with the Phase 19A override:
```bash
/home/mahdi/Ubuntu-Setup/scripts/08-desktop-verify.sh
/home/mahdi/Ubuntu-Setup/scripts/09-visual-verify.sh
```

---

## 7. Independent Rollback Commands

```bash
# Revert ONLY window button position (back to left side)
/home/mahdi/Ubuntu-Setup/scripts/19-window-controls-rollback.sh --position-only

# Revert ONLY traffic-light colors (keep buttons on right)
/home/mahdi/Ubuntu-Setup/scripts/19-window-controls-rollback.sh --colors-only

# Revert BOTH position and colors
/home/mahdi/Ubuntu-Setup/scripts/19-window-controls-rollback.sh --all
```

Add `--dry-run` to preview any rollback first. Reopen GTK apps afterward.

---

## 8. Manual Visual Verification Checklist

After applying and reopening apps, confirm visually:
- [ ] Order on **right** side is **Yellow Minimize → Green Maximize/Restore → Red Close (rightmost)**.
- [ ] Buttons render as crisp **~14px circular dots** (not ovals or clipped squares) with balanced spacing.
- [ ] Titlebar height did **not** grow taller.
- [ ] Hovering reveals clear dark glyphs (`−`, `□`/`+`, `×`) with smooth transition.
- [ ] Clicking **Minimize** minimizes, **Maximize** toggles maximize/restore (not fullscreen), **Close** closes.
- [ ] Unfocused/backdrop windows dim smoothly to muted graphite (`#48484A`).
- [ ] Maximized windows keep comfortable corner spacing and clickable targets.
- [ ] Tab close buttons (Ptyxis, Text Editor), dialog buttons, menus, and toolbars are **untouched**.
- [ ] Keyboard focus shows a subtle `#64A8FF` ring on Tab navigation.
- [ ] Check non-GTK apps (Brave, Firefox, ChatGPT, Antigravity App/IDE, Obsidian, ONLYOFFICE, Telegram, VLC, LocalSend) and note which use custom titlebars as expected.

---

*Note: Phase 19A stops cleanly here. Do NOT modify the app grid, dock, top panel, login screen, lock screen, file manager sidebar, audio, firewall, or deferred Phase 13 / Clipboard Indicator.*
