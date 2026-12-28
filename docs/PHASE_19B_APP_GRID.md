# Phase 19B — Native Application Grid Organization & Icon Consistency

**Status:** Scripts prepared, syntax-checked & isolated-tested — **pending live host execution & visual confirmation**  
**Date:** 2026-12-27  
**Recorded Prior Milestone:** **Phase 19A.4** completed (**`PASS=18 FAIL=0 WARN=0`**; Antigravity IDE working in `/opt/antigravity-ide` with AppArmor `userns` profile and `chrome-sandbox` `root:root 0755`; `antigravity-app` preserved; **native right-side `:minimize,maximize,close` approved** with custom traffic-light CSS removed; display scaling is **user-managed**).

> [!IMPORTANT]
> Do **not** claim visual completion until you run the scripts on your live host session and inspect `Super+A` visually.

---

## 1. Objective & Native Approach
- Clean, macOS Launchpad-inspired app grid using **native GNOME 50 schemas only**:
  - `org.gnome.desktop.app-folders`
  - `org.gnome.desktop.app-folders.folder`
- Zero new extensions, zero extra background processes, zero third-party launchers, zero `sudo`.
- **Dock favorites respected:** GNOME hides pinned Dock apps from the app grid. Never unpins Dock favorites; dynamically skips any folder with `< 2` visible non-Dock apps (zero empty or 1-app folders!).
- **Unrelated folders preserved:** Existing folders and `app-picker-layout` are never blindly reset.

---

## 2. WhatsApp & Gemini Icon Correction
Both `hellskitchen-whatsapp.desktop` and `hellskitchen-gemini.desktop` currently use generic browser-style `Icon=web-browser`.

| App | Icon ID (XDG) | Verified Source | Why |
| :--- | :--- | :--- | :--- |
| **WhatsApp** | `hellskitchen-whatsapp` | Local `/usr/share/icons/Papirus/64x64/apps/whatsapp.svg` *(green speech-bubble phone SVG; zero network needed)* | Matches Papirus-Dark natively; crisp scalable SVG |
| **Google Gemini** | `hellskitchen-gemini` | Official HTTPS `https://www.gstatic.com/lamda/images/gemini_sparkle_v002_d4735304ff6292a690345.svg` *(or `--gemini-file PATH`)* | **Avoids** Papirus's unrelated grey/orange `gemini.svg` protocol browser icon! |

- Stored under `~/.local/share/icons/hicolor/scalable/apps/` (or `256x256/apps/` for PNG).
- Validates SVG/PNG format and rejects HTML pages, executables, `<script>` tags, and invalid sizes.
- Updates **only** the `Icon=` line inside existing user launchers — preserves `Exec`, browser profile, auth, `StartupWMClass`, shortcuts, and Dock favorites.
- **Wayland limitation (honest):** Brave `--app=` windows may occasionally group under Brave's icon in the Overview/Alt+Tab depending on Wayland WM-class matching — launcher icons in the Dock and App Grid still display uniquely!

---

## 3. Exact Host Execution Commands (No `sudo`)

```bash
# 1. Read-only audit of all live desktop launchers, folders & icons
/home/mahdi/Ubuntu-Setup/scripts/19-app-grid-audit.sh

# 2. Preview folder plan (dry-run — respects your live Dock favorites!)
/home/mahdi/Ubuntu-Setup/scripts/19-app-grid.sh --dry-run

# 3. Preview WhatsApp & Gemini icon updates
/home/mahdi/Ubuntu-Setup/scripts/19-app-icons.sh --dry-run

# 4. Apply folders & icons independently
/home/mahdi/Ubuntu-Setup/scripts/19-app-grid.sh --apply
/home/mahdi/Ubuntu-Setup/scripts/19-app-icons.sh --apply

# 5. Verify configuration, icon validity & preserved invariants
/home/mahdi/Ubuntu-Setup/scripts/19-app-grid-verify.sh
```

*(If Google's `gstatic.com` SVG URL is unreachable or moved, download an official Gemini SVG/PNG manually and pass `--gemini-file ~/Downloads/<file>`.)*

Open **`Super+A`** to inspect the organized grid visually. Manual drag-and-drop works natively in GNOME 50 if you want to tweak page/icon positions.

---

## 4. Independent Rollback
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-app-grid-rollback.sh --folders --dry-run
/home/mahdi/Ubuntu-Setup/scripts/19-app-grid-rollback.sh --folders   # keeps any unrelated user-added folders
/home/mahdi/Ubuntu-Setup/scripts/19-app-grid-rollback.sh --icons     # restores original .desktop + removes managed icons
/home/mahdi/Ubuntu-Setup/scripts/19-app-grid-rollback.sh --all
```

---

## 5. Sandbox Validation Results
- `bash -n` passed on all 5 Phase 19B scripts.
- Isolated temporary-`HOME` tests passed:
  - HTML & `<script>` SVG rejection verified.
  - Valid SVG install updated `Icon=` only (`Exec`, `StartupWMClass`, `Categories` byte-preserved).
  - `19-app-grid-verify.sh` reported `FAIL=0`.
  - `19-app-grid-rollback.sh --icons` restored original launchers & removed managed icons cleanly.
  - `19-app-grid.sh --dry-run` dynamically skipped `Communication` inside sandbox (`< 2` visible apps) without creating a 1-app folder.

---

*Stopping cleanly after Phase 19B preparation. Phase 19C/19D/19E/20 not started.*
