# Project Requirements — HellsKitchen OS *(Authoritative)*

> **Effective Date:** 2026-12-26  
> **Status:** Authoritative specification — **supersedes conflicting earlier requirements** (specifically: audio troubleshooting is **cancelled**, and primary visual direction shifts to **modern macOS-inspired Space Grey / Graphite + Soft Blue**).

---

## 1. User Profile

**Computer Science Student & AI-First Developer**
- Regularly builds academic and personal software projects
- Frequently performs web development (JavaScript/TypeScript, Node.js, Python)
- Relies heavily on **AI-assisted programming** (Antigravity primary agent + cloud AI)
- Multitasks heavily across browser, IDE, terminal, docs, and project tools
- Works daily on **dual 1920×1080 @ 60 Hz monitors** (`eDP-1` + `HDMI-A-2`)
- Needs a **stable, fast, primary-and-only operating system**

---

## 2. Priority Hierarchy (Strict Order)

1. **System stability**
2. **Performance & responsiveness**
3. **Programming productivity**
4. **AI-assisted workflow**
5. **Resource efficiency**
6. **Battery efficiency** *(70.02% battery health / 25.34 Wh remaining)*
7. **Premium visual appearance**
8. **Maintainability & recoverability**

---

## 3. Target Hardware & Platform Baseline

- **Laptop:** Walton Tamarind EX7 Pro (`WTEX41U7BL`, Clevo/Kapok `1558:40c1`)
- **CPU / GPU:** Intel Core i7-10510U (4C/8T) / Intel UHD Graphics Comet Lake GT2 (`i915`)
- **RAM / Storage:** 16 GB class (`14.81 GiB` usable) / `WALTON WS151` 512 GB SATA SSD (`ext4`, `431 GiB` free)
- **OS / Desktop:** Ubuntu `26.04.1 LTS` (`resolute`), Kernel `7.0.0-56-generic`, **GNOME Shell `50.1`**, **Wayland**
- **Audio (Confirmed Working):** Laptop built-in speakers work; external **C-Media USB sound card** is used intentionally.

---

## 4. Authoritative Scope & Exclusions

### In Scope
- Verified user configuration backups + Timeshift `RSYNC` system snapshot before changes
- Intel Comet Lake hardware video acceleration (`intel-media-va-driver-non-free`, `vainfo`)
- Live security verification (UFW, AppArmor, listening ports, microcode/GDS status)
- Modern macOS-inspired dark desktop (**Space Grey / Graphite + Soft Blue**, native GNOME 50 features first)
- Lightweight `Ptyxis` + `Zsh` + `Starship` + core CLI developer terminal
- Modular core dev environment (with project-specific stacks deferred until actually needed)
- Antigravity-first, cloud-based AI development workflow
- Bilingual English + Bangla font/input readiness (on demand, lightweight)
- Full rollback procedures & clean documentation

### Explicitly Out of Scope (Do NOT Do)
- ❌ **Audio troubleshooting or modifications** *(CANCELLED — preserve existing audio, PipeWire, WirePlumber, ALSA, USB audio, and kernel audio parameters untouched)*
- ❌ **Ollama, local LLMs, or large local AI models**
- ❌ **Installing another desktop environment** (KDE, Hyprland, XFCE, etc.)
- ❌ **Heavy live wallpapers, excessive real-time blur, unnecessary monitoring widgets**
- ❌ **Duplicate apps, duplicate dev environments, duplicate GNOME extensions**
- ❌ **Conflicting power managers** (do **not** install `tlp` alongside `power-profiles-daemon`)
- ❌ **Speculative kernel/GRUB tweaks, aggressive debloating, or `apt autoremove` without approval**
- ❌ **Disabling existing security protections** or modifying BIOS/Secure Boot automatically
- ❌ **Pre-installing project-specific stacks** (Docker, PostgreSQL, MySQL, Java, Flutter, Android Studio, ML) before actually needed
- ❌ **Pre-installing additional programming languages, runtimes, frameworks, package managers, databases, containers, or dev apps** until required by a specific project *(On-Demand Strategy effective 2026-12-26; Phase 13 marked `DEFERRED — ON-DEMAND INSTALLATION`)*
  - *Explicit Phase 14 authorized exceptions:* **Brave Browser Stable**, **Official OpenAI ChatGPT Desktop**, **Google Antigravity Standalone IDE** (separate from preserved `antigravity-app`), **Gemini Brave Web-App launcher**, and **Obscura headless browser** (`~/.local/bin/obscura`, rendering binary, no stealth/daemon).

---

## 5. Preserved Historical Records

All Phase 01 and Phase 06 audit reports remain intact as historical baselines:
- `SYSTEM_REPORT.md`, `HARDWARE_REPORT.md`
- `docs/AUDIO_REPORT.md` *(retained for history — no further audio action)*
- `docs/BASELINE_BACKUP.md`, `docs/RECOVERY_PLAN.md`, `docs/GRAPHICS_REPORT.md`, `docs/SECURITY_REPORT.md`, `docs/PHASE_06_SUMMARY.md`


---

## Final Approved Preferences Addendum (Effective 2026-12-27 — Phase 19E)

Supersedes any conflicting earlier notes above:
- **Window Controls:** Native **right-side** `:minimize,maximize,close` (custom traffic-light CSS removed).
- **Display Scaling:** **User-managed** (obsolete mandatory `125%` laptop check retired).
- **Color Palette:** **Graphite Focus + Blue Glass** (supersedes Catppuccin Mocha).
- **Dock & Window UX:** Ubuntu Dock `minimize-or-previews`, smart placement (`center-new-windows=false`), current-workspace tiling popup, thin `2px` `#64A8FF` active window outline.
- **Antigravity Standalone IDE:** Protected `/opt/antigravity-ide` + AppArmor `userns` profile + `chrome-sandbox 0755` (working `/opt/Antigravity/` preserved).
- **Web Apps:** Native Brave `--app-id=` PWAs for WhatsApp & Gemini (replacing URL-mode `--app=` launchers).
- **Touchpad:** `FTCS1000` clickpad (`fingers`, `adaptive`, `natural-scroll=true`, `speed=0.0`, DWT `true`); external mice untouched.
- **Deferred / Unresolved:** Phase 13 (on-demand), Clipboard Indicator, Intel GDS (`06-8e-0c`, `0x100`), MMIO SMT exposure, Secure Boot (`Setup Mode`).


---

## Recovery & Reproducibility Addendum (Phase 20A — 2026-12-27)
- Portable recovery backups MUST use an **explicit allowlist** (zero credentials, SSH/GPG keys, browser profiles, cookies, keyrings, history, `.env`, or personal projects).
- Monitor configuration (`monitors.xml`) is **hardware-specific** and NEVER auto-restored onto different hardware.
- Private data (`~/Development`, `~/AI-Workspace`, `~/Documents`, `~/Pictures`) uses a **separate** interactive `gpg` AES256 encrypted archive stored offline.
- Fresh rebuilds use **`recovery/setup.sh`** + **`recovery/manifests/applications.json`** (never blindly reinstalling all 1754 dpkg packages or running superseded historical scripts).
