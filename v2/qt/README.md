# Qt Styling Policy — HellsKitchen OS 2.0

## Intentional Decision

HellsKitchen OS 2.0 keeps the system's existing **`qt5-gtk-platformtheme` (5.15.18)** and **`qt6-gtk-platformtheme` (6.10.2)** packages without forcing global `QT_QPA_PLATFORMTHEME` overrides or installing `qt5ct`, `qt6ct`, or `Kvantum`.

### Why
- Zero extra daemons or environment conflicts across Snap, Wayland, and XWayland Qt apps.
- Qt5/Qt6 applications already follow GTK colors, fonts (`Inter 11`), icons (`WhiteSur-dark`), cursors (`WhiteSur-cursors`), and dark/light preference through the GTK platform plugin when supported.
- Prevents broken dialogs, unreadable text, or mismatched layouts inside specialized Qt applications (such as VLC or developer tools).

## When to Revisit

Only install `qt6ct` / `qt5ct` or `qt6-style-kvantum` if a specific Qt application exhibits a concrete visual defect during regression testing. If needed later, test per-application via `QT_QPA_PLATFORMTHEME=qt6ct <app>` before considering any session-wide drop-in.
