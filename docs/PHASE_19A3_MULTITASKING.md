# Phase 19A.3 — Window Management, Multitasking & Rendering Fix

**Status:** Configuration scripts, focus indicator & A/B test suite ready — **pending live host execution & visual confirmation**  
**Date:** 2026-12-27  
**Host Diagnostic Source:** [phase19a2-diagnostics-20261227-024229.txt](file:///home/mahdi/Ubuntu-Setup/logs/phase19a2-diagnostics-20261227-024229.txt)

---

## 1. Confirmed Live Host State (from `phase19a2-diagnostics-20261227-024229.txt`)

- **Session:** GNOME Shell `50.1` · Wayland · Dual `1920×1080` (`HDMI-2` primary `100%`, `eDP-1` secondary currently **`100%`** in live `monitors.xml` — reverted from the Dec 26 `125%` backup!).
- **Placement / Focus:** `center-new-windows = true`, `focus-mode = 'click'`, `focus-new-windows = 'smart'`, `raise-on-click = true`, `auto-raise = false`, `edge-tiling = false` (owned by Tiling Assistant), `dynamic-workspaces = true`.
- **Ubuntu Dock:** `click-action = 'focus-or-appspread'`, `middle-click-action = 'launch'`, `show-windows-preview = true`, `default-windows-preview-to-open = false`, `multi-monitor = false`, `scroll-action = 'switch-workspace'`.
- **Tiling Assistant:** `enable-tiling-popup = true`, `tiling-popup-all-workspace = true`, `enable-tile-animations = true`, `enable-untile-animations = true`, `enable-raise-tile-group = true`, `focus-hint = 0`, `focus-hint-color = 'rgb(203,67,20)'` (Ubuntu orange).
- **Blur my Shell:** v81 enabled (static blur on panel + dock only; apps/overview/appfolder blur all `false`).
- **Phase 19A CSS:** Both GTK3 & GTK4 managed files present; `button-layout = ':minimize,maximize,close'`.
- **Display diagnostic bug fixed:** Replaced fragile `gdbus` regex parser in [19-window-diagnostics.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-window-diagnostics.sh) with native PyGI `Gio.bus_get_sync` D-Bus unpacking.

---

## 2. Verified Source-Code Findings

### A. Ubuntu Dock `click-action = 'minimize-or-previews'`
Confirmed directly in `/usr/share/gnome-shell/extensions/ubuntu-dock@ubuntu.com/appIcons.js:662–683`:
- **Unopened app:** launches the application.
- **Single window (plain left-click):** minimizes if focused; activates/raises if minimized or unfocused.
- **Multiple windows:** opens thumbnail previews (`this._windowPreviews()`) — **no** abrupt full-screen `appSpread`.
- **Middle-click:** preserved as `'launch'` (opens a new window).
- **Hover preview limitation (honest):** Ubuntu Dock does **not** natively implement Windows-style hover-only thumbnail popups on mouseover. `show-windows-preview` controls previews inside the **right-click menu**, and left-click triggers previews when >1 window is open.

### B. Tiling Assistant Persistent Focus Outline (`focus-hint`)
Confirmed directly in `/usr/share/gnome-shell/extensions/tiling-assistant@ubuntu.com/src/extension/focusHint.js`:
- `focus-hint = 3` (**`STATIC_OUTLINE`**) IS a genuine **persistent** outline around the active window (not a temporary flash!).
- `focus-hint-outline-style = 1` (**`BORDER`**) draws ONLY a border (transparent interior — no solid fill).
- `focus-hint-outline-size = 2` gives a thin, unobtrusive `2px` outline (replaces the default `8px`!).
- `focus-hint-outline-border-radius = 12` matches Libadwaita rounded windows.
- `focus-hint-color = 'rgb(100,168,255)'` matches exact **`#64A8FF`** accent (replaces Ubuntu orange!).
- Automatically hides on **maximized & fullscreen** windows (`focusHint.js:704–709`).
- Zero extra extensions, zero flashing, zero thick borders.

### C. Smart Window Placement & Stacking
- Setting `org.gnome.mutter center-new-windows = false` enables Mutter's smart non-overlapping placement algorithm while preserving click-to-focus, raise-on-click, and manual positioning.
- Setting `tiling-assistant.tiling-popup-all-workspace = false` prevents windows from other workspaces cluttering snap popups.
- `org.gnome.mutter edge-tiling` stays `false` (Tiling Assistant owns edge snapping — avoids duplicate conflict).
- `tiling-assistant.enable-raise-tile-group` is **left unchanged** (`true`) — no evidence yet that it causes unwanted stacking.
- **Limitation:** Smart placement reduces unnecessary overlap, and Tiling Assistant handles snapping (`Super+Left/Right/Up/Down`), but GNOME does **not** automatically force every floating app into a non-overlapping tiled layout.

---

## 3. Recommended Execution Order (No `sudo` Needed)

### Part A — Immediate Conservative Configuration Corrections
*(Separate from experimental rendering diagnostics!)*

```bash
# 1. Preview all 3 safe multitasking fixes (read-only)
/home/mahdi/Ubuntu-Setup/scripts/19-window-management.sh --dry-run

# 2. Apply smart placement + minimize-or-previews + current-workspace tiling popup
/home/mahdi/Ubuntu-Setup/scripts/19-window-management.sh --apply --all-safe

# 3. Preview & optionally apply subtle 2px #64A8FF active window outline
/home/mahdi/Ubuntu-Setup/scripts/19-focus-indicator.sh --dry-run
/home/mahdi/Ubuntu-Setup/scripts/19-focus-indicator.sh --apply

# 4. Verify live configuration & preserved invariants
/home/mahdi/Ubuntu-Setup/scripts/19-window-management-verify.sh

# 5. Re-run fixed read-only display diagnostic (after setting eDP-1 to 125% in GNOME Settings)
/home/mahdi/Ubuntu-Setup/scripts/19-window-diagnostics.sh
```

### Part B — Display Scaling (`eDP-1` → `125%`)
In **Settings → Displays**, select **Built-in Display (`eDP-1`)** → set Scale to **`125%`** (keep `HDMI-2` at **`100%`**, preserve `1920×1080 @ 60 Hz`), click **Apply**, and confirm **Keep Changes** only if sharp. Never edit `monitors.xml` directly or touch `text-scaling-factor`.

### Part C — Experimental Rendering & Flicker Diagnostics
Follow [RENDERING_TEST_GUIDE.md](file:///home/mahdi/Ubuntu-Setup/docs/RENDERING_TEST_GUIDE.md) using [19-animation-test.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh) (`test0` → `test4`) to isolate which component causes `scale-x`/`scale-y = inf`, `Error in size change accounting`, and flicker.

---

## 4. Independent Rollback Commands
```bash
# Revert any Phase 19A.2/19A.3 multitasking change independently:
/home/mahdi/Ubuntu-Setup/scripts/19-window-management-rollback.sh --smart-placement
/home/mahdi/Ubuntu-Setup/scripts/19-window-management-rollback.sh --dock-preview
/home/mahdi/Ubuntu-Setup/scripts/19-window-management-rollback.sh --tiling-popup

# Revert active window outline:
/home/mahdi/Ubuntu-Setup/scripts/19-focus-indicator.sh --rollback

# Emergency restore if an A/B rendering test was interrupted:
/home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --restore
```

---

## 5. Application Window Buttons (Manual Native Options Only)
Right-side coloured GTK buttons (`:minimize,maximize,close`, `#FEBC2E` / `#28C840` / `#FF5F57`) are preserved. For full per-app details, see [APPLICATION_TITLEBARS.md](file:///home/mahdi/Ubuntu-Setup/docs/APPLICATION_TITLEBARS.md):
- **Brave:** Settings → Appearance → *Use system title bar and borders*
- **Obsidian:** Settings → Appearance → Window frame style → *Native frame*
- **Antigravity IDE:** `"window.titleBarStyle": "native"` in user `settings.json`
- **Antigravity App:** Check Settings for `window.titleBarStyle` (custom frame if absent — no ASAR patching)
- **ChatGPT Desktop:** Custom frame (no official native frame toggle guaranteed — do not patch)

---

*Visual/usability fixes are NOT claimed complete until verified live on the host desktop. Stopping cleanly after Phase 19A.3 — app grid organization not started.*
