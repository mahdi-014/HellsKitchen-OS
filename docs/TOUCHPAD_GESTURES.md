# Touchpad Multitouch Gestures — HellsKitchen OS (Phase 19D)

**Hardware:** `FTCS1000:00 2808:0101 Touchpad` (FocalTech I2C-HID Precision Clickpad)  
**Verified Capabilities (from `/proc/bus/input/devices`):**
- `PROP`: `POINTER`, `BUTTONPAD` (single physical hinge clickpad)
- `KEY`: `BTN_LEFT`, `BTN_TOUCH`, `BTN_TOOL_FINGER`, `DOUBLETAP`, `TRIPLETAP`, `QUADTAP`, **`QUINTTAP`** (**up to 5-finger hardware multitouch**)
- `ABS`: Multitouch Protocol B (`ABS_MT_SLOT`, `ABS_MT_POSITION_X/Y`, `ABS_MT_TOOL_TYPE`, `ABS_MT_TRACKING_ID`)
- **Palm rejection hardware note:** No `ABS_MT_PRESSURE` / `ABS_MT_TOUCH_MAJOR` axes advertised → palm rejection relies on **`disable-while-typing = true`** + libinput edge/timer heuristics.

---

## 1. Gesture Classification (Honest Breakdown)

| Gesture | Action | Class | Notes |
| :--- | :--- | :---: | :--- |
| **1-finger tap** | Left click | **A. Native GNOME** | Enabled via `tap-to-click = true` |
| **2-finger tap / click** | Right click anywhere on pad | **A. Native GNOME** | Enabled via `click-method = 'fingers'` (macOS-style) |
| **2-finger scroll** | Smooth vertical & horizontal scroll | **A. Native GNOME** | `two-finger-scrolling-enabled = true`; direction is user choice |
| **Tap + drag** | Select text / drag windows | **A. Native GNOME** | `tap-and-drag = true` (optional `--drag-lock`) |
| **3-finger swipe UP** | Enter **Overview** → swipe UP again for **App Grid** | **A. Native GNOME (Wayland)** | Built straight into GNOME Shell 50 Mutter |
| **3-finger swipe DOWN** | Return from App Grid → Overview → Desktop | **A. Native GNOME (Wayland)** | Built straight into GNOME Shell 50 Mutter |
| **3-finger swipe LEFT/RIGHT** | Switch workspaces horizontally | **A. Native GNOME (Wayland)** | Smooth 1:1 follow on Wayland (`workspaces-only-on-primary` applies) |
| **2-finger pinch-to-zoom** | Zoom pages, PDFs, images | **B. App-Specific** | Works natively in Firefox, Brave, Loupe, Papers (Wayland); varies in Electron/Qt |
| **2-finger horizontal swipe back/forward** | Browser history navigation | **B. App-Specific** | Supported in Firefox/Brave on Wayland when page isn't horizontally scrollable |
| **Workspace swipe across secondary monitor** | Moves primary workspace (unless spanned) | **C. Hardware / GNOME Mode** | Native `workspaces-only-on-primary = true` keeps `eDP-1` pinned cleanly while `HDMI-2` switches |
| **4-finger custom app gestures / window snap swipes** | Custom bindings | **D. Unsupported Natively** | Would require optional tools like Touchégg/Fusuma — **NOT installed** per zero-daemon policy |

---

## 2. Extension Conflict Check
- **Blur my Shell v81:** Static panel/dock blur only; does **not** capture touchpad gestures.
- **Ubuntu Dock (`minimize-or-previews`):** Scroll-on-dock switches workspaces; does **not** override 3-finger gestures.
- **Tiling Assistant:** Uses pointer edge drag + keyboard shortcuts; does **not** block native 3-finger Overview/workspace swipes.

---

## 3. Manual Physical Gesture Verification Checklist
Automated checks confirm GSettings **only**. Test physically on your laptop touchpad:
- [ ] Single-finger tap clicks cleanly; double-tap drags a window or selects text.
- [ ] Two-finger tap & two-finger physical click open the right-click context menu anywhere on the pad.
- [ ] Two-finger vertical/horizontal scrolling feels smooth in Files, Brave, and Terminal.
- [ ] Three-finger swipe **UP** opens Overview; a second swipe **UP** opens App Grid.
- [ ] Three-finger swipe **DOWN** returns cleanly to Desktop.
- [ ] Three-finger swipe **LEFT/RIGHT** switches workspaces smoothly.
- [ ] Typing rapidly in Terminal/editor does **not** cause accidental palm clicks or cursor jumps (`disable-while-typing`).
- [ ] External **A4Tech USB** / **2.4G wireless mouse** works simultaneously with its own independent speed & scroll direction.
- [ ] Pinch-to-zoom tested in Brave/Firefox/Image Viewer.
