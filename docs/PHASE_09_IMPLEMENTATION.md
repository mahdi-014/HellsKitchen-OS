# Phase 09 Implementation — Premium Visual Transformation

**Design:** **HYBRID — GRAPHITE FOCUS + BLUE GLASS**  
**Date:** 2026-12-26 (+06:00)  
**Prerequisite Recorded:** Phase 08 passed (**`PASS: 35 / FAIL: 0 / WARN: 0`**, 21 applied, 17 already compliant) + approved Graphite Blue wallpaper active.

> [!IMPORTANT]
> **Honest Execution Boundary:** Inside the sandbox, live GNOME D-Bus and interactive `sudo` are unavailable. **Zero packages were installed and zero live desktop settings were changed here.** All 4 modular Phase 09 scripts were created, syntax-checked (`bash -n`), and dry-run verified against real Ubuntu 26.04.1 / GNOME 50.1 schemas.

---

## 1. Completed Changes (Scripts, Compatibility & APT Verification)

| Deliverable | Status | Details |
| :--- | :--- | :--- |
| [09-visual-assets.sh](file:///home/mahdi/Ubuntu-Setup/scripts/09-visual-assets.sh) | ✅ Created & Verified | Applies `Papirus-Dark` icons, `Bibata-Modern-Ice` cursor (`24px`), and refined `ubuntu-dock` (`42px`, `force-straight-corner=false`, `0.64` opacity, `#1c2434` tint, `#64a8ff` dot, border-width `0`). Validates actual theme dirs before applying; saves `UNSET`/`EXPLICIT` state separately (`phase09-assets-state-*.tsv`). |
| [09-glass-effects.sh](file:///home/mahdi/Ubuntu-Setup/scripts/09-glass-effects.sh) | ✅ Created & Verified | Captures pre-blur perf baseline (`logs/phase09-perf-baseline-*.txt`); verifies `blur-my-shell@aunetx` `metadata.json` declares GNOME Shell `50`; enables **static blur strictly on Top Panel + Dock**; explicitly **disables** app/terminal/editor/overview/appfolder/lockscreen/screenshot/window-list/coverflow blur; saves independent rollback state. |
| [09-visual-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/09-visual-verify.sh) | ✅ Created & Verified | Read-only check of packages, theme dirs, icons, cursor, dock, Phase 08 invariants, Blur my Shell safe settings, `gnome-shell` RSS, and user-session JS errors. |
| [09-visual-rollback.sh](file:///home/mahdi/Ubuntu-Setup/scripts/09-visual-rollback.sh) | ✅ Created & Verified | Independent rollback: `--assets`, `--glass`, or `--all` (with `--dry-run` support). |

- `bash -n`: **0 syntax errors** on all 4 scripts.
- `09-visual-assets.sh --dry-run`: **`Unsupported=0`** (`Changes=9 Skipped=6`).
- `09-glass-effects.sh --dry-run`: cleanly detected `blur-my-shell@aunetx` not installed and printed safe install steps.

---

## 2. Packages Verified via APT Simulation *(Pending Host Install)*

`apt-get -s install papirus-icon-theme bibata-cursor-theme`: **`0 upgraded, 2 newly installed, 0 to remove, 0 not upgraded.`**

| Package | Candidate Version | Official Origin | Purpose |
| :--- | :--- | :--- | :--- |
| `papirus-icon-theme` | `20250501+git20260316-0ubuntu1` | `Ubuntu:26.04/resolute` | Dark consistent icon pack (`Papirus-Dark`) |
| `bibata-cursor-theme` | `2.0.6-1build1` | `Ubuntu:26.04/resolute` | Minimal crisp cursor (`Bibata-Modern-Ice`, `24px`) |
| `gnome-shell-extension-manager` *(optional)* | `0.6.5-1` | `Ubuntu:26.04/resolute` | Safe UI to install `Blur my Shell` user extension |

*Not in Ubuntu `resolute` APT:* `gnome-shell-extension-blur-my-shell` (install as user extension via Extension Manager or EGO #3193), `papirus-folders` (skipped — optional future user-level asset).

---

## 3. Blur my Shell — GNOME Shell 50.1 Compatibility

- **Extension:** `blur-my-shell@aunetx` — https://extensions.gnome.org/extension/3193/blur-my-shell/
- **Verified Support:** Releases v76–81+ explicitly list compatibility with **GNOME Shell `50` and `51`**, including GNOME 50 fixes for panel/popup styling.
- **Ubuntu Dock Compatibility:** Native integration via `org.gnome.shell.extensions.blur-my-shell.dash-to-dock` (with `override-background=false` so our `#1c2434` blue-grey tint from Ubuntu Dock is preserved!).
- **Safety Gate Built In:** `09-glass-effects.sh` parses `metadata.json` and **aborts safely** if the installed copy does not declare `50` in `shell-version`.

---

## 4. Required Host Terminal Commands *(Run Sequentially)*

```bash
# 1. Install official icon & cursor themes (interactive sudo, no -y)
sudo apt install papirus-icon-theme bibata-cursor-theme

# 2. Apply icons, cursor (24px) & refined Ubuntu Dock (NO sudo)
/home/mahdi/Ubuntu-Setup/scripts/09-visual-assets.sh

# 3. Verify Phase 09A right away
/home/mahdi/Ubuntu-Setup/scripts/09-visual-verify.sh
```

**Optional — Enable Subtle Static Glass Blur (Top Panel + Dock ONLY):**
```bash
# 4. Install official Extension Manager (if you want GUI install for Blur my Shell)
sudo apt install gnome-shell-extension-manager
# -> Open Extension Manager -> Browse -> install "Blur my Shell" by aunetx
#    (or via browser: https://extensions.gnome.org/extension/3193/blur-my-shell/)

# 5. Apply strict static blur config (Panel + Dock ONLY; app/terminal/lock blur OFF)
/home/mahdi/Ubuntu-Setup/scripts/09-glass-effects.sh

# 6. Verify everything + check runtime JS error count & gnome-shell RSS
/home/mahdi/Ubuntu-Setup/scripts/09-visual-verify.sh
```

---

## 5. Performance Considerations (Intel UHD GT2 + Dual 1080p60)

- **Static blur** samples the wallpaper *once* rather than re-blurring moving windows every frame — dramatically lower GPU/battery cost than dynamic blur!
- **All coding, terminal, editor, app, lockscreen, screenshot, overview, appfolder, window-list, and coverflow blur effects are explicitly DISABLED.**
- `override-background-dynamically=true` makes the top panel turn opaque when a window is maximized for maximum text readability.
- `09-glass-effects.sh` automatically logs pre-blur `gnome-shell` RSS, RAM, and CPU temperatures to `logs/phase09-perf-baseline-*.txt` for before/after comparison.

---

## 6. Verification Results *(Sandbox vs Host)*

- **Sandbox:** `bash -n` OK on all 4 scripts · `09-visual-assets.sh --dry-run` `Unsupported=0` · APT simulation `0` removals · `Blur my Shell` GNOME 50 compatibility verified.
- **Host:** Pending execution of commands in Section 4 (paste output of `09-visual-verify.sh` to confirm!).

---

## 7. Individual Component Rollback Instructions

```bash
# Roll back ONLY Blur my Shell (restores native transparency instantly)
/home/mahdi/Ubuntu-Setup/scripts/09-visual-rollback.sh --glass

# Roll back ONLY icons, cursor & dock refinement
/home/mahdi/Ubuntu-Setup/scripts/09-visual-rollback.sh --assets

# Roll back ALL Phase 09 changes
/home/mahdi/Ubuntu-Setup/scripts/09-visual-rollback.sh --all
```
*(Emergency fallback: `gsettings set org.gnome.shell disable-user-extensions true` from TTY `Ctrl+Alt+F3`, or restore Timeshift snapshot `2026-12-26_22-07-48`.)*

---

## 8. Remaining Native Visual Limitations (Documented & Skipped)

Without patching system CSS or adding custom `user-theme` CSS, Ubuntu Dock GSettings does **not** expose:
- **Custom bottom screen-edge margin** (controlled by CSS, skipped cleanly)
- **Custom icon-to-icon spacing** (controlled by CSS, skipped cleanly)
- **Numeric container `border-radius`** (only boolean `force-straight-corner=false` exists)
- **Blue Papirus folder accent (`papirus-folders`)** — not packaged in Ubuntu 26.04 APT (default `Papirus-Dark` uses clean blue-grey folders; custom tint can be added optionally later)
- **Antigravity custom icon** — preserved intact (no launcher override modified)

*Stopped here before terminal (`Ptyxis` + `Zsh` + `Starship`) and dev-environment customization.*
