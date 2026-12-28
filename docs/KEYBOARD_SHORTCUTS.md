# Keyboard Shortcuts Reference — HellsKitchen OS

> Quick-reference cheat sheet for a **keyboard-first CS student & AI developer** on **Ubuntu 26.04.1 LTS / GNOME Shell 50.1 (Wayland)** with **dual `1920×1080` monitors**.

---

## 1. Launch Apps & Capture *(Phase 10)*

| Shortcut | Action | Alternate (Preserved) | Status |
| :--- | :--- | :--- | :--- |
| **`Super + Enter`** | **Ptyxis Terminal** | `Ctrl + Alt + T` | Added by `10-productivity.sh` |
| **`Super + E`** | **Files (Nautilus)** | — | Added by `10-productivity.sh` |
| **`Super + B`** | **Firefox Browser** | — | Added by `10-productivity.sh` |
| **`Super + Shift + A`** | **Antigravity IDE** | — | Custom binding (`/opt/Antigravity/antigravity-app`) |
| **`Super + Shift + S`** | **Interactive Screenshot** | `Print` | Added by `10-productivity.sh` |
| `Shift + Print` | Full-screen screenshot | — | Native default |
| `Alt + Print` | Window screenshot | — | Native default |

---

## 2. Window Management

| Shortcut | Action | Alternate | Notes |
| :--- | :--- | :--- | :--- |
| **`Alt + F4`** | **Close focused window** | — | Preserved (see `Super + Q` conflict note below) |
| **`Super + H`** | **Minimize focused window** | — | Native GNOME default |
| **`Super + Up`** | Maximize window | `Alt + F10` | Tiling Assistant |
| **`Super + Down`** | Restore / unmaximize window | — | Tiling Assistant |
| **`Super + Left`** | Tile window left half | `Super + Numpad 4` | Tiling Assistant |
| **`Super + Right`** | Tile window right half | `Super + Numpad 6` | Tiling Assistant |
| **`Super + Numpad 7/9/1/3`** | Quarter tiling (TL/TR/BL/BR) | — | Tiling Assistant |
| **`Super + Tab`** | Switch applications | `Alt + Tab` (windows) | Native default |

> [!WARNING]
> **`Super + Q` Conflict Notice:** Ubuntu Dock reserves **`Super + Q`** (`dash-to-dock.shortcut`) to briefly reveal the dock with numbered quick-launch overlays (`Super+1`…`Super+9`).  
> - **Safe Default:** Keep `Alt + F4` for Close Window (and `Super + Q` for Dock Overlay).  
> - **Conflict-Free Alternative:** Bind `Super + Shift + Q` manually if you prefer a Super-based close shortcut without disabling the dock overlay.

---

## 3. Dual Monitors & Dynamic Workspaces

| Shortcut | Action | Alternate |
| :--- | :--- | :--- |
| **`Super + Shift + Left / Right`** | Move window to **left / right monitor** | `Super + Shift + Up / Down` |
| **`Super + Page Up / Down`** | Switch **workspace** left / right | `Super + Alt + Left / Right` · `Ctrl + Alt + Left / Right` |
| **`Super + Shift + Page Up / Down`** | Move window to **workspace** left / right | `Super + Shift + Alt + Left / Right` |
| **`Super + P`** | Display projection / monitor switch | `XF86Display` |
| **3-Finger Swipe Up/Down** | Overview / App Grid | Touchpad native Wayland |
| **3-Finger Swipe Left/Right** | Switch workspaces | Touchpad native Wayland |

---

## 4. System, Search & Input

| Shortcut | Action |
| :--- | :--- |
| **`Super`** | **GNOME Overview & Native Search** (Apps, Settings, Files) |
| **`Super + A`** | Application Grid |
| **`Super + S`** | Quick Settings |
| **`Super + Space`** | Switch Input Language (`EN` ↔ future `BN`) |
| **`Super + L`** | Lock Screen |
| **`Super + 1…5`** | Launch/focus pinned Dock apps *(Files, Firefox, Antigravity, Ptyxis, Settings)* |
