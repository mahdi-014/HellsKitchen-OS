# Nautilus File Manager & Workspace Guide — Phase 19C

**Installed Stack:** `nautilus 1:50.2.2-0ubuntu0.2` · `gnome-sushi 50.0-0ubuntu0.1` · Native GNOME 50 / GTK4  
**Policy:** Zero extra software, zero extensions, zero `sudo`, zero file moves/deletes.

---

## 1. Configured Sidebar Bookmarks (`~/.config/gtk-3.0/bookmarks`)

Added **only** when the directory exists (existing bookmarks & standard XDG folders preserved untouched; zero duplicate URIs or labels):

| Sidebar Label | Path |
| :--- | :--- |
| **AI Workspace** | `~/AI-Workspace` |
| **Development** | `~/Development` |
| **Academic** | `~/Development/Academic` |
| **Personal Projects** | `~/Development/Personal` |
| **Knowledge Base** | `~/Documents/Mahdi-Knowledge-Base` |

*(Even in GTK4 / Nautilus 50, GNOME reads and writes sidebar bookmarks from `~/.config/gtk-3.0/bookmarks`.)*

---

## 2. Native Preferences & Shortcuts

| Feature | Setting / Behavior | Status |
| :--- | :--- | :--- |
| Alphabetical natural sort | `org.gnome.nautilus.preferences.default-sort-order = 'name'` (ascending) | Enforced |
| Folders before files | `org.gtk.{,gtk4.}Settings.FileChooser.sort-directories-first = true` | Enforced |
| Double-click to open | `click-policy = 'double'` | Enforced |
| Hidden files off by default | `show-hidden-files = false` (**`Ctrl+H`** toggles instantly) | Enforced |
| Location bar | `always-use-location-entry = false` (**`Ctrl+L`** edits path anytime) | Preserved |
| Safe deletion / Trash | `show-delete-permanently = false` | Preserved |
| Local thumbnails | `show-image-thumbnails = 'local-only'` (`thumbnail-limit = 50`) | Preserved |
| New tab | **`Ctrl+T`** (native Nautilus) | Preserved |
| Quick preview | **`Space`** (`gnome-sushi 50.0`) | Preserved |
| **Per-folder list view** | **Limitation:** Nautilus 50 exposes ONLY global `default-folder-viewer` in GSettings. Global view mode is **not** changed without approval — press **`Ctrl+1`** (List) or **`Ctrl+2`** (Icon) anytime. | Honest note |

---

## 3. Workspace Organization Notes
- Existing `~/Development` (`Academic`, `Personal`, `Web`, `Python`, `AI`, `OpenSource`, `Practice`, `Playground`) and `~/AI-Workspace` hierarchies are already clean and well-separated — **zero** new folders or duplicate hierarchies are needed.
- Suggestion only: keep `~/Downloads` periodic-empty and store active course/code repositories strictly under `~/Development/Academic` or `~/Development/Personal` (no automatic moves performed).

---

## 4. Exact Host Commands (No `sudo`)

```bash
# 1. Read-only audit
/home/mahdi/Ubuntu-Setup/scripts/19-files-audit.sh

# 2. Preview bookmarks & native preferences
/home/mahdi/Ubuntu-Setup/scripts/19-files-configure.sh --dry-run

# 3. Apply both (or independently: --bookmarks / --preferences)
/home/mahdi/Ubuntu-Setup/scripts/19-files-configure.sh --apply --all

# 4. Verify
/home/mahdi/Ubuntu-Setup/scripts/19-files-verify.sh
```

Close and reopen **Files** (Nautilus) if bookmarks don't refresh immediately.

### Independent Rollback
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-files-rollback.sh --bookmarks --dry-run
/home/mahdi/Ubuntu-Setup/scripts/19-files-rollback.sh --bookmarks    # keeps post-install user bookmarks!
/home/mahdi/Ubuntu-Setup/scripts/19-files-rollback.sh --preferences
/home/mahdi/Ubuntu-Setup/scripts/19-files-rollback.sh --all
```

---

*Stopping cleanly before Phase 19D. Papirus-Dark, Graphite Blue look, native right-side window controls, Dock, focus indicator, scaling, dual-monitor layout, shortcuts, and Bangla input remain untouched.*
