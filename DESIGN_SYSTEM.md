# Design System — HellsKitchen OS *(FINAL)*

> **FINAL DESIGN:** **HYBRID — GRAPHITE FOCUS + BLUE GLASS**  
> **Status:** Confirmed authoritative visual specification (2026-12-26).  
> **Detailed implementation guide & checklist:** [DESKTOP_DESIGN.md](file:///home/mahdi/Ubuntu-Setup/DESKTOP_DESIGN.md)

---

## 1. Locked Color Palette

| Role | Token | Hex | Usage |
| :--- | :--- | :--- | :--- |
| **Primary Background** | Canvas / Void | **`#111113`** | Deepest backdrop, desktop base, panel/chrome foundation |
| **Application Background** | Graphite Base | **`#1C1C1E`** | Main window, editor, and terminal opaque background |
| **Secondary Surface** | Graphite Elevated | **`#2C2C2E`** | Sidebars, popovers, cards, inputs, tabs |
| **Accent Color** | **Soft Blue** | **`#64A8FF`** | Focus states, active toggles, links, minimal dock dots |
| **Primary Text** | Soft White | **`#F5F5F7`** | Headings, primary UI labels, code foreground |
| **Secondary Text** | Cool Zinc | **`#A1A1AA`** | Metadata, subtitles, hints, muted icons |

**Derived Glass Tokens (Dock & Top Panel Only):**
- **Top Panel Dark Glass:** `rgba(17, 17, 19, 0.62)` + subtle light blur
- **Dock Blue-Tinted Glass:** `rgba(28, 36, 52, 0.68)` + `1px` border `rgba(100, 168, 255, 0.16)` + subtle blur
- **Coding & Terminal Windows:** **`#1C1C1E` at `100%` opacity** (zero blur, maximum clarity & scroll smoothness)

---

## 2. Core Visual Rules

- **Desktop:** macOS-inspired minimalism, dark graphite abstract wallpaper (**static — no live/video animations**), **no desktop icons**, **no unnecessary widgets**.
- **Dock:** Bottom-centered floating rounded pill reusing **`ubuntu-dock@ubuntu.com`**, blue-tinted glass, intelligent auto-hide, **~40 px icons**, minimal indicators.
- **Top Panel:** Minimal transparent dark glass, **centered clock**, essential system indicators only (no monitoring widgets).
- **Windows:** Graphite dark surfaces, **left-side macOS-style controls** (`close,minimize,maximize:`), subtle rounded corners where natively supported, **opaque coding & terminal windows**, minimal shadows.
- **Typography:** **`Inter`** (desktop UI) · **`JetBrains Mono`** (programming & terminal) · **`Noto Sans Bengali`** (Bangla fallback, already installed).
- **Performance & Blur Boundary:** Restrict blur **exclusively to the dock and top panel**. Dual `1920×1080` Intel UHD GT2, native Wayland, lightweight animations, zero duplicate functionality, reversible user-level settings only, **never modify system theme files**.
