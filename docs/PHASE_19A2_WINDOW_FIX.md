# Phase 19A.2 — Display Scaling, Window Management & Multitasking Audit

**Status:** Diagnostic-first scripts & docs ready — **waiting for live host diagnostic output before applying changes**  
**Date:** 2026-12-27  
**Recorded Prior Milestone:** Phase 19A host verification **`PASS=9 FAIL=0 WARN=0`** *(native GTK traffic-light buttons work; other apps retain own controls)*

> [!IMPORTANT]
> Do **not** run `--apply` speculatively and do **not** report visual/usability bugs fixed yet. Run [19-window-diagnostics.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-window-diagnostics.sh) on your live GNOME Wayland session first and share its report so every fix is strictly evidence-based.

---

## 1. Evidence-Based Audit of Phases 08, 09, 10, 17 & 19A

Inspected saved scripts and baseline backups (`backups/user-session-20261226-220719/`, `backups/phase08–10-state-*.tsv`):

| Finding | Source Verified | Likelihood of Causing Reported Issue |
| :--- | :--- | :--- |
| `org.gnome.mutter center-new-windows = true` (Ubuntu default) | Verified schema default | **HIGH — Unexpected overlap:** Every new floating window spawns dead-center directly over the previous window. Setting `false` enables Mutter's smart non-overlapping placement without forcing tiling. |
| `dash-to-dock.click-action = 'focus-or-appspread'` (Ubuntu default) | Verified schema default | **HIGH — Awkward click/preview:** Clicking a dock icon with >1 window jumps into full-screen appspread instead of a clean thumbnail preview popup (`'focus-or-previews'`). |
| `tiling-assistant.tiling-popup-all-workspace = true` | Verified in baseline `dconf/shell-extensions-all.ini` | **MEDIUM — Cross-workspace clutter:** Pulls windows from *other workspaces* into Tiling Assistant's snap popup on the current workspace. |
| `dash-to-dock.multi-monitor = false` | Phase 08 (`08-desktop-native.sh`) | **INFO — Dual-monitor behavior:** Dock appears only on primary `HDMI-2` (intentional Phase 08 choice). On `eDP-1`, switch via `Super` Overview or `Alt+Tab`/`Super+Tab`. |
| `switch-windows = ['<Alt>Tab']` vs `switch-applications = ['<Super>Tab']` | Verified schema defaults | **INFO — Switching confusion:** `Alt+Tab` cycles individual windows (current workspace only), while `Super+Tab` groups by application (all workspaces). Confirm live values via diagnostics. |
| `eDP-1` already `<scale>1.25</scale>` in baseline backup | Verified in `backups/user-session-20261226-220719/monitors.xml` | **INFO — Needs live check:** Built-in display was already 125% (`y=216`) in the Dec 26 backup, external `HDMI-2` was 100% primary. Verify live state via `19-window-diagnostics.sh`. |
| `blur-my-shell` dynamic panel/overview toggles | Phase 09B (`09-glass-effects.sh`) | **LOW–MEDIUM — Check logs:** Static blur only (panel + dock; `+2.2 MiB` RSS; apps/overview/appfolder blur all `false`). `panel.override-background-dynamically=true` and `dash-to-dock.unblur-in-overview=true` are worth checking against live `journalctl`. |
| Phase 19A GTK CSS (`gtk3.css` / `gtk4.css`) | Inspected selectors & box model | **LOW — Unlikely:** GTK4 click targets are `24×24px` (`14px` dot); GTK3 targets are `22×22px` (`14px` + `4px` transparent border). Zero rules touch resize handles, drag areas, or titlebar height. Check live `journalctl` for any GTK CSS parser warnings. |

No changes from Phases 08, 10, 17, or 19A altered `focus-mode`, `raise-on-click`, `auto-raise`, `enable-animations`, `monitors.xml`, or `experimental-features`.

---

## 2. Diagnostic Breakdown (A–G)

| Area | What Live Diagnostics Checks | Non-Destructive Next Step |
| :--- | :--- | :--- |
| **A. Dock hover previews** | `dash-to-dock.show-windows-preview`, `preview-size-scale` | Check if preview is clipped/lagging under Blur my Shell or fractional scaling. |
| **B. Dock click previews** | `dash-to-dock.click-action`, `default-windows-preview-to-open` | Candidate fix: `'focus-or-appspread'` → `'focus-or-previews'`. |
| **C. App switching previews** | `switch-applications`, `switch-windows`, `current-workspace-only`, `tilegroups-in-app-switcher` | Keep existing bindings; verify whether `Alt+Tab` vs `Super+Tab` matches expectation. |
| **D. Overview window thumbnails** | `blur-my-shell.overview.blur`, `journalctl` Mutter/Clutter errors | Already `false` in Phase 09B; verify zero JS errors. |
| **E. Tiling Assistant snap previews** | `enable-tiling-popup`, `tiling-popup-all-workspace`, `enable-tile-animations`, `overridden-settings` | Candidate fix: `tiling-popup-all-workspace` → `false`. |
| **F. Open/close animations** | `enable-animations`, `enable-tile-animations`, `enable-untile-animations`, `journalctl` | Preserve smooth animations; diagnose only if journal reports frame drops/errors. |
| **G. Stacking & focus** | `focus-mode`, `focus-new-windows`, `raise-on-click`, `auto-raise`, `attach-modal-dialogs`, `center-new-windows` | Candidate fix: `center-new-windows` → `false` (smart non-overlapping placement). |

### Temporary Isolated Extension Conflict Tests (Manual, Reversible)
Only run these **if** diagnostics show errors or stutter — do **not** leave extensions permanently disabled:
```bash
# Test Blur my Shell temporarily (re-enable right after testing)
gnome-extensions disable blur-my-shell@aunetx
# ...test window preview/open/close smoothness...
gnome-extensions enable blur-my-shell@aunetx

# Test Tiling Assistant temporarily (re-enable right after testing)
gnome-extensions disable tiling-assistant@ubuntu.com
# ...test drag/snap/maximize/overlap...
gnome-extensions enable tiling-assistant@ubuntu.com
```
*(Do NOT disable `ubuntu-dock@ubuntu.com` permanently or reset the GNOME desktop.)*

---

## 3. Evidence-Based Before / After Table

| Setting | Schema Default / Baseline | Candidate Target | Live Status |
| :--- | :--- | :--- | :--- |
| `eDP-1` scale (`HDMI-2` kept `100%`) | `1.25` (Dec 26 backup) | `1.25` (125%) via GNOME Settings | **Unverified live** (check diagnostics) |
| `org.gnome.mutter.center-new-windows` | `true` | `false` (smart non-overlap) | **Pending diagnostic + `--apply`** |
| `dash-to-dock.click-action` | `'focus-or-appspread'` | `'focus-or-previews'` | **Pending diagnostic + `--apply`** |
| `tiling-assistant.tiling-popup-all-workspace` | `true` (Dec 26 backup) | `false` (current workspace only) | **Pending diagnostic + `--apply`** |
| `org.gnome.desktop.wm.preferences.focus-mode` | `'click'` | `'click'` (preserved) | Verified default |
| `org.gnome.desktop.wm.preferences.raise-on-click` | `true` | `true` (preserved) | Verified default |
| `org.gnome.desktop.wm.preferences.auto-raise` | `false` | `false` (preserved) | Verified default |
| `org.gnome.desktop.wm.preferences.button-layout` | `':minimize,maximize,close'` | `':minimize,maximize,close'` (Phase 19A) | Preserved |
| `org.gnome.desktop.interface.enable-animations` | `true` | `true` (preserved) | Verified default |
| `org.gnome.desktop.interface.text-scaling-factor` | `1.0` | `1.0` (never substitute for display scale) | Preserved |
| `Super+Left/Right/Up/Down/H`, `Alt+F4`, `Super+Shift+Left/Right`, `Super+Space` | Existing | Preserved unchanged | Preserved |

> **Automatic non-overlap limitation:** Native Mutter smart placement (`center-new-windows=false`) avoids dead-center stacking, and Tiling Assistant handles snapping (`Super+Left/Right/Up/Down`), but GNOME does **not** automatically force every floating app into a tiled non-overlapping layout. Per project policy, **no** extra tiling extension is installed.

---

## 4. Safe Host Execution Workflow (No `sudo`)

### Step 1 — Run Read-Only Diagnostics First
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-window-diagnostics.sh
```
Share the output (or the saved file printed from `logs/phase19a2-diagnostics-*.txt`) before applying any change.

### Step 2 — Preview & Apply Conservative Fixes *(Only After Reviewing Diagnostics)*
```bash
# Dry-run preview (read-only)
/home/mahdi/Ubuntu-Setup/scripts/19-window-management.sh --dry-run

# Apply all 3 safe fixes (or pick individually: --smart-placement / --dock-preview / --tiling-popup)
/home/mahdi/Ubuntu-Setup/scripts/19-window-management.sh --apply --all-safe

# Verify live settings & invariants
/home/mahdi/Ubuntu-Setup/scripts/19-window-management-verify.sh
```

### Step 3 — Independent Rollback (If Anything Feels Worse)
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-window-management-rollback.sh --smart-placement
/home/mahdi/Ubuntu-Setup/scripts/19-window-management-rollback.sh --dock-preview
/home/mahdi/Ubuntu-Setup/scripts/19-window-management-rollback.sh --tiling-popup
# or revert all three:
/home/mahdi/Ubuntu-Setup/scripts/19-window-management-rollback.sh --all
```

---

## 5. Preserved Unchanged
- Graphite Blue wallpaper, Ubuntu Dock floating pill appearance, Blur my Shell static blur config, Phase 19A `:minimize,maximize,close` & `#FEBC2E`/`#28C840`/`#FF5F57` colors, audio/USB, UFW, Git/GitHub, terminal, AI apps & credentials, power defaults (`0.30%` idle CPU), Phase 13 deferred, Clipboard Indicator deferred.
- Stopping cleanly before app grid organization or other visual changes.
