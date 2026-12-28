# AI Productivity Guide — HellsKitchen OS

## 1. AI Keyboard Shortcuts *(Conflict-Free)*

| Shortcut | Action | Phase |
| :--- | :--- | :--- |
| **`Super + Shift + A`** | **Antigravity App** | Phase 10 *(preserved)* |
| **`Super + Shift + I`** | **Antigravity Standalone IDE** | Phase 14 |
| **`Super + Shift + C`** | **ChatGPT Desktop** | Phase 14 |
| **`Super + Shift + G`** | **Gemini (Brave Web App)** | Phase 14 |
| **`Super + Shift + H`** | **GitHub** (`https://github.com`) | Phase 14 |
| **`Super + Enter`** | Ptyxis Terminal | Phase 10 *(preserved)* |
| **`Super + E`** | Files (Nautilus) | Phase 10 *(preserved)* |
| **`Super + B`** | Default Browser | Phase 10 *(preserved)* |

## 2. Resource Efficiency on `i7-10510U` / `16 GB RAM` / Dual 1080p
- **Launch on demand:** Do **not** autostart Brave, ChatGPT, Gemini, and both Antigravity apps simultaneously.
- **Brave Memory Saver:** In `brave://settings/system`, consider enabling *Memory Saver* so idle AI tabs sleep gracefully without disabling security or hardware acceleration.
- **Keep hardware acceleration ON** (Intel `iHD` VA-API verified in Phase 03!).
- **Obscura:** Runs one-shot CLI commands only — **0 MB idle RAM**, zero daemon.

## 3. Optional: Make Brave Your Default Browser
```bash
xdg-settings set default-web-browser brave-browser.desktop
# Revert to Firefox anytime:
xdg-settings set default-web-browser firefox_firefox.desktop
```

## 4. Manual Brave Gemini Web-App Alternative
If you prefer Brave's built-in installer over `14-gemini-setup.sh`:
Open `https://gemini.google.com/` in Brave → **Menu (≡) → Save and share → Install page as app…**
