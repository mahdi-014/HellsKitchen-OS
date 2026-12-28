# Display Scaling Guide — HellsKitchen OS (125% Built-in Display)

**Environment:** Ubuntu `26.04.1 LTS` · GNOME Shell `50.1` · Wayland · Intel UHD Comet Lake (`i915`)  
**Target:** **`125%` (`1.25`)** on built-in `eDP-1` · **Preserve `100%` (`1.0`)** on external `HDMI-2` (primary)

---

## 1. Verified Baseline Configuration (Dec 26 Backup)

From `backups/user-session-20261226-220719/monitors.xml`:

| Connector | Monitor | Native Mode | Logical Position | Scale | Primary |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`HDMI-2`** | `HCS WDF13C22I` (external) | `1920×1080 @ 60.000 Hz` | `(0, 0)` | **`1.0` (`100%`)** | **Yes** |
| **`eDP-1`** | `CMN 0x14ff` (built-in) | `1920×1080 @ 60.008 Hz` | `(1920, 216)` | **`1.25` (`125%`)** | No |

- `layoutmode`: **`logical`**
- `org.gnome.mutter experimental-features`: **`['scale-monitor-framebuffer', 'xwayland-native-scaling']`** (already Ubuntu 26.04 default — enables clean fractional scaling and crisp XWayland scaling without extra hacks!)
- Notice the vertical alignment math: `1080 / 1.25 = 864` logical px height. At `y=216` (`1080 − 864`), the built-in display is **bottom-aligned** with `HDMI-2` (for centered alignment, `y=108` would be used — optional, adjustable visually in GNOME Settings).

> **Important:** The live `~/.config/monitors.xml` may differ from the Dec 26 backup. Run [19-window-diagnostics.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-window-diagnostics.sh) to verify whether `125%` is **already active** right now.

---

## 2. How to Apply or Confirm `125%` Safely (Recommended Method)

Use **GNOME Settings** — it validates supported fractional scales against Mutter and includes an **automatic 20-second revert confirmation** if anything looks wrong:

1. Press `Super`, open **Settings → Displays**.
2. Click the **Built-in Display** (`eDP-1`, CMN 1920×1080).
3. Verify:
   - **Resolution:** `1920 × 1080`
   - **Refresh Rate:** `60.00 Hz`
   - **Orientation:** Landscape
   - **Scale:** **`125%`**
4. Click **HDMI-2** (external monitor) and confirm its **Scale** remains **`100%`** (unchanged) and **Primary Display** / relative arrangement match your physical desk.
5. Click **Apply** → confirm **Keep Changes** only if text, icons, and mouse transitions look sharp.

### Back Up Live `monitors.xml` First (Optional One-Liner, No `sudo`)
```bash
cp -p ~/.config/monitors.xml "/home/mahdi/Ubuntu-Setup/backups/monitors-backup-$(date +%Y%m%d-%H%M%S).xml"
```

---

## 3. What We Intentionally Do NOT Do
- **Do NOT overwrite `~/.config/monitors.xml` directly** — manual edits can leave mismatched serials, coordinates, or black screens until removed from TTY.
- **Do NOT use `xrandr`** — Wayland ignores X11 `xrandr` display layout changes.
- **Do NOT substitute `text-scaling-factor`** — keep `org.gnome.desktop.interface.text-scaling-factor = 1.0`; text scaling inflates fonts without scaling icons, window chrome, or UI proportions cleanly.
- **Do NOT blindly overwrite `org.gnome.mutter.experimental-features`** — preserve `['scale-monitor-framebuffer', 'xwayland-native-scaling']`.

---

## 4. App Crispness & Mixed-DPI Notes (`100%` + `125%`)
- **Native Wayland apps** (Nautilus, Ptyxis, Settings, Text Editor, Firefox Wayland, GTK4/Libadwaita) render crisp at both `100%` and `125%` simultaneously.
- **Electron / Chromium apps** (Brave, ChatGPT Desktop, Antigravity App/IDE, Obsidian) may briefly look softer when dragged between `100%` (`HDMI-2`) and `125%` (`eDP-1`) if running under XWayland; `xwayland-native-scaling` already mitigates this on Ubuntu 26.04.1.
- **Performance note:** Fractional framebuffer scaling on Intel UHD Comet Lake GT2 uses slightly more GPU fill-rate on `eDP-1` than integer `100%`, typically negligible for desktop/coding work (monitor only if stutter appears).

---

## 5. Emergency Revert (If a Display Change Ever Goes Wrong)
1. Wait **20 seconds** inside GNOME Settings without clicking Keep Changes — Mutter auto-reverts.
2. If already saved, re-open **Settings → Displays** and switch `eDP-1` back to `100%`, or restore your timestamped `monitors-backup-*.xml` copy into `~/.config/monitors.xml` and log out/in.
