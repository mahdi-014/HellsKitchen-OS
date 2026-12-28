# Phase 14 Implementation — Essential AI Applications & Productivity Workflow

**Date:** 2026-12-26 (+06:00)  
**Policy:** On-demand programming policy **remains active** (Phase 13 deferred). Explicitly authorized exceptions: **Brave Stable**, **Official ChatGPT Desktop**, **Antigravity Standalone IDE**, **Gemini Web App (Brave)**, and **Obscura Headless Browser**.

> [!IMPORTANT]
> **Honest Execution Boundary:** Zero packages were installed, zero remote binaries were downloaded, and zero live shortcuts/dock favorites were modified inside the sandbox. All 11 scripts were created, syntax-checked (`bash -n`), and dry-run verified. All official installation instructions require your host terminal execution/approval.

---

## 1. Existing Applications *(Preserved Untouched)*
| Application | Package / Version | Desktop ID | Status |
| :--- | :--- | :--- | :--- |
| **Antigravity App** | `antigravity-app` `2.43.1` (`/opt/Antigravity/antigravity-app`) | `antigravity-app.desktop` | ✅ Preserved |
| **Firefox** | `firefox` `1:1snap1-0ubuntu9.1` | `firefox_firefox.desktop` | ✅ Preserved |
| **Files / Ptyxis / Settings** | GNOME 50.1 defaults | `org.gnome.Nautilus.desktop`, `org.gnome.Ptyxis.desktop`, `org.gnome.Settings.desktop` | ✅ Preserved |

## 2. Newly Required Applications *(Authorized Phase 14)*
| Application | Official Source | Method | Ubuntu 26.04 x64 Status | Est. Disk |
| :--- | :--- | :--- | :--- | :--- |
| **Brave Browser Stable** | https://brave.com/linux/ | Signed DEB822 APT repo (`brave-browser`) | Compatible (`x86_64`) | ~400 MB |
| **ChatGPT Desktop** | https://learn.chatgpt.com/docs/linux/linux-app | Official OpenAI `.deb` (`amd64`) | Public preview supported | ~300–500 MB |
| **Antigravity Standalone IDE** | https://antigravity.google/download/ | Official Google `.deb` / `.tar.gz` (separate from `antigravity-app`) | Compatible (`x86_64`) | ~400–700 MB |
| **Gemini Web App** | https://gemini.google.com/ | Brave `--app=` launcher *(no native Linux app exists!)* | Works via Brave | <1 MB |
| **Obscura Headless Browser** | https://github.com/h4ckf0r0day/obscura/releases | Precompiled `obscura-x86_64-linux.tar.gz` → `~/.local/bin/obscura` | glibc 2.35+ compatible | ~15–60 MB |

*(Exact download/installed size for Obscura, ChatGPT `.deb`, and Antigravity IDE is reported live by each script after download — never guessed!)*

## 3. Proposed Dock Order *(Pending All 8 Desktop IDs Installed)*
1. `Files` (`org.gnome.Nautilus.desktop`) — ✅ Found
2. `Brave` (`brave-browser.desktop`) — ⏳ Missing
3. `ChatGPT` (`chatgpt.desktop`) — ⏳ Missing
4. `Gemini` (`hellskitchen-gemini.desktop`) — ⏳ Missing
5. `Antigravity App` (`antigravity-app.desktop`) — ✅ Found
6. `Antigravity IDE` (`antigravity.desktop` / `antigravity-ide.desktop`) — ⏳ Missing
7. `Ptyxis Terminal` (`org.gnome.Ptyxis.desktop`) — ✅ Found
8. `Settings` (`org.gnome.Settings.desktop`) — ✅ Found

`14-ai-dock.sh` refuses to alter `favorite-apps` until all 8 desktop IDs are present.

## 4. Keyboard Shortcut Conflict Check
**Zero conflicts detected** across all GNOME schemas for:
- `Super + Shift + C` → ChatGPT Desktop
- `Super + Shift + G` → Gemini (Brave Web App)
- `Super + Shift + I` → Antigravity Standalone IDE
- `Super + Shift + H` → GitHub (`xdg-open https://github.com`)

Preserved intact: `Super+Enter`, `Super+E`, `Super+B`, `Super+Shift+A` (Antigravity App), `Super+Space`, `Super+L`, `Super+Tab`, `Alt+F4`.

## 5. Generated Scripts (All `bash -n` Verified & Dry-Run Tested)
- [14-brave-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-brave-install.sh)
- [14-chatgpt-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-chatgpt-install.sh)
- [14-antigravity-ide-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-antigravity-ide-install.sh)
- [14-gemini-setup.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-gemini-setup.sh)
- [14-obscura-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-obscura-install.sh)
- [14-obscura-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-obscura-verify.sh)
- [14-ai-workspace.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-ai-workspace.sh)
- [14-ai-shortcuts.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-ai-shortcuts.sh)
- [14-ai-dock.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-ai-dock.sh)
- [14-ai-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-ai-verify.sh)
- [14-ai-rollback.sh](file:///home/mahdi/Ubuntu-Setup/scripts/14-ai-rollback.sh)

## 6. Exact Host Execution Commands *(Run Sequentially)*

```bash
# A. Install Brave Browser Stable (interactive sudo, signed DEB822 APT repo)
/home/mahdi/Ubuntu-Setup/scripts/14-brave-install.sh

# B. Download official ChatGPT Desktop .deb from https://learn.chatgpt.com/docs/linux/linux-app
#    Verify published SHA-256, then install via APT:
/home/mahdi/Ubuntu-Setup/scripts/14-chatgpt-install.sh ~/Downloads/chatgpt_amd64.deb

# C. Download official Antigravity Standalone IDE (.deb or .tar.gz) from https://antigravity.google/download/
#    (NOT Antigravity App!), then install cleanly side-by-side:
/home/mahdi/Ubuntu-Setup/scripts/14-antigravity-ide-install.sh ~/Downloads/<antigravity-ide-file>

# D. Create Gemini Brave Web-App launcher (NO sudo)
/home/mahdi/Ubuntu-Setup/scripts/14-gemini-setup.sh

# E. Install & verify Obscura headless browser (paste published SHA-256 from GitHub Releases!)
/home/mahdi/Ubuntu-Setup/scripts/14-obscura-install.sh
/home/mahdi/Ubuntu-Setup/scripts/14-obscura-verify.sh

# F. Create ~/AI-Workspace + 15 reusable prompts (NO sudo)
/home/mahdi/Ubuntu-Setup/scripts/14-ai-workspace.sh

# G. Register AI shortcuts & update dock once all apps are installed (NO sudo)
/home/mahdi/Ubuntu-Setup/scripts/14-ai-shortcuts.sh
/home/mahdi/Ubuntu-Setup/scripts/14-ai-dock.sh

# H. Final Phase 14 verification
/home/mahdi/Ubuntu-Setup/scripts/14-ai-verify.sh
```

## 7. Manual Sign-In Requirements
- **ChatGPT Desktop:** Sign in manually inside the app (no automatic login, no browser cookie import).
- **Antigravity Standalone IDE:** Sign in manually if prompted (**existing `antigravity-app` auth & conversations remain untouched**).
- **Gemini Web App:** Sign in manually inside the Brave app window.
- **Brave Browser:** Optionally sign in / import nothing automatically. To make Brave default later (optional):
  ```bash
  xdg-settings set default-web-browser brave-browser.desktop
  ```

## 8. Rollback Instructions
```bash
# Restore dock favorites, remove Phase 14 AI shortcuts (keeps Phase 10 Antigravity App!), remove Gemini launcher
/home/mahdi/Ubuntu-Setup/scripts/14-ai-rollback.sh

# Remove Obscura binary (user-level)
rm -f ~/.local/bin/obscura

# Optional manual APT removals (never automatic):
# sudo apt remove brave-browser chatgpt antigravity
```
