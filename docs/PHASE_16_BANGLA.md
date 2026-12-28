# Phase 16 — Minimal Bangla Language, Typing & Academic Fonts

**Date:** 2026-12-27 (+06:00)  
**Prerequisite Recorded:** Phase 17B passed (**`PASS=14 FAIL=0 WARN=0`** — **idle CPU `0.30%` over 120s**, GNOME Shell `0.05%`, AI bg `0.02%`, **`11,570.2 MiB` available RAM**, CPU temp **`47°C → 36°C`**, PSI `0.00`/`0.00`).  
**System Language:** Remains **English (`en_US`)**. **No Fcitx5, no PPAs, no extra font bundles.**

---

## 1. Audit Summary (Verified Read-Only)

| Component | Verified Status |
| :--- | :--- |
| **IBus Framework** | `ibus 1.5.34~rc2`, `ibus-gtk`, `ibus-gtk3`, `ibus-gtk4` **already installed** |
| **Conflicting Frameworks** | `fcitx5` **absent** ✅ |
| **English Layout / Switch** | `sources=[('xkb', 'us')]`, `switch-input-source=['<Super>space', 'XF86Keyboard']` |
| **Official `ibus-avro`** | Candidate **`1.2+git20230914-3`** (`Ubuntu:26.04/resolute`, **`7.8 MB`**, `0` extra deps, **`0` removals!**) |
| **`Noto Sans Bengali`** | **Already installed** (`Regular` + `Bold`) — `sans-serif:lang=bn` ✅ |
| **`Noto Serif Bengali`** | **Already installed** (`Regular` + `Bold`) — `serif:lang=bn` ✅ |
| **Extra Font Packages Needed** | **NONE (0 MB!)** |
| **Preserved Fonts** | `Inter 11`, `JetBrains Mono 11`, Ptyxis `JetBrains Mono 12` |

*(Note: `monospace:lang=bn` resolves to `FreeSerif.ttf`; zero global fontconfig overrides applied since prose/docs use Noto Sans/Serif Bengali cleanly.)*

---

## 2. Scripts Created (`scripts/`, all `bash -n` OK & Dry-Run Tested)
- [16-bangla-audit.sh](file:///home/mahdi/Ubuntu-Setup/scripts/16-bangla-audit.sh) — Read-only audit of IBus, fonts, fallback & Avro XML.
- [16-bangla-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/16-bangla-install.sh) — Official `ibus-avro` only (APT sim, interactive `[y/N]`, zero `-y`, blocks if `fcitx5` present).
- [16-bangla-configure.sh](file:///home/mahdi/Ubuntu-Setup/scripts/16-bangla-configure.sh) — Dynamically discovers the **real installed Avro engine ID** (XML / `ibus list-engine`), backs up `input-sources`, appends cleanly without overwriting English or `Super+Space`.
- [16-bangla-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/16-bangla-verify.sh) — Verifies package, fonts, fallbacks, English layout, Avro source, and prints manual GUI checklist (**never claims GUI typing passed automatically**).
- [16-bangla-rollback.sh](file:///home/mahdi/Ubuntu-Setup/scripts/16-bangla-rollback.sh) — Restores only `org.gnome.desktop.input-sources.sources`.

---

## 3. Exact Host Terminal Commands

```bash
# 1. Install official ibus-avro (interactive sudo, 1 pkg, 7.8 MB, 0 removals)
/home/mahdi/Ubuntu-Setup/scripts/16-bangla-install.sh

# 2. Discover real engine ID & append Avro alongside English (NO sudo!)
/home/mahdi/Ubuntu-Setup/scripts/16-bangla-configure.sh

# 3. Verify package, fonts, input sources & preserved English/Inter/JetBrains Mono
/home/mahdi/Ubuntu-Setup/scripts/16-bangla-verify.sh
```

> [!NOTE]
> **If Avro doesn't appear immediately in the top-bar `EN`/`BN` indicator:** **log out and log back into GNOME Wayland once** (no reboot required) so `ibus-daemon` loads the newly installed engine cleanly.

**Rollback (anytime):**
```bash
/home/mahdi/Ubuntu-Setup/scripts/16-bangla-rollback.sh
# Optional package removal: sudo apt remove ibus-avro
```
