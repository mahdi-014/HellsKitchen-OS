# Phase 11 Implementation — Professional Developer Terminal

**Date:** 2026-12-26 (+06:00)  
**Prerequisite Recorded:** Phase 10 passed (**`PASS: 17 / FAIL: 0 / WARN: 1`**, `Super+Q` conflict intentionally skipped, `Alt+F4` close-window preserved).  
**Terminal:** Existing **`Ptyxis 50.1-1ubuntu2`** (zero extra terminal emulators installed).

> [!IMPORTANT]
> **Honest Execution Boundary:** Zero packages were installed, zero user dotfiles were modified, and zero live Ptyxis GSettings were changed inside the sandbox. All modular configs and 4 scripts were created, validated (`bash -n`, `tomllib`), and dry-run tested against Ubuntu 26.04.1 official APT metadata & real Ptyxis schemas.

---

## 1. Environment Audit Summary

- **Login shell (`$SHELL`):** `/bin/bash` *(preserved untouched; `chsh` NOT run automatically)*
- **Available shells:** `/bin/sh`, `/bin/bash`, `/bin/rbash`, `/bin/dash`, `/bin/screen` (`zsh` not installed yet)
- **Existing Ptyxis profile (from verified backup):** Default UUID `2449a910be28d57695fe5ff56b2fb444`
- **Existing Ptyxis shortcuts (preserved untouched!):** Copy `<Control>c`, Paste `<Control>v`, Select All `<Control>a`
- **Fonts verified ready:** `JetBrains Mono` (`JetBrainsMono-Regular.ttf`) + `Noto Sans Bengali` (`NotoSansBengali-Regular.ttf`) — **zero Nerd Fonts needed!**
- **Existing dotfiles:** Not mounted inside sandbox (backup runs safely on host before any modification without printing contents).

---

## 2. Packages Verified (Official Ubuntu `26.04/resolute` — Zero Third-Party Repos)

**Simulation (`apt-get -s install`):** **`0 upgraded, 14 newly installed, 0 to remove, 0 not upgraded.`**

| Package | Candidate Version | Status |
| :--- | :--- | :--- |
| `zsh` | `5.9-8ubuntu3` | Pending host approval |
| `zsh-autosuggestions` | `0.7.1-1build1` | Pending host approval |
| `zsh-syntax-highlighting` | `0.8.0-2build1` | Pending host approval |
| `starship` | `1.22.1-9ubuntu1` | Pending host approval |
| `zoxide` | `0.9.8-1` | Pending host approval |
| `fzf` | `0.67.0-1` | Pending host approval |
| `ripgrep` | `15.1.0-1ubuntu1` | Pending host approval |
| `bat` *(binary: `batcat`)* | `0.25.0-5ubuntu1` | Pending host approval |
| `btop` | `1.4.6-2` | Pending host approval |

*Unavailable packages:* **0** · *Already installed:* **0** · *Excluded:* Oh My Zsh, remote scripts, extra terminal emulators.

---

## 3. Modular Configs & Scripts Created

### Configs
- [hellskitchen.zsh](file:///home/mahdi/Ubuntu-Setup/configs/zsh/hellskitchen.zsh) — History hygiene (50k, dedup, shared, ignore-space), fast cached `compinit -C` (case-insensitive), safe aliases, `zoxide`, `fzf` (Graphite palette), `starship`, `zsh-autosuggestions`, and **`zsh-syntax-highlighting` loaded strictly last**. Zero network calls.
- [starship.toml](file:///home/mahdi/Ubuntu-Setup/configs/starship/starship.toml) — Minimal two-line prompt (`#64A8FF` dir, `#B4BEFE` git branch, status counts, Python venv+version, Node version, `>2s` duration, `#76D7A4`/`#FF6B6B` `❯`), hides `user@host` locally while showing on SSH/root. Pure Unicode/ASCII.
- [hellskitchen-graphite.palette](file:///home/mahdi/Ubuntu-Setup/configs/ptyxis/hellskitchen-graphite.palette) — Official Ptyxis `.palette` (`#111113` bg, `#F5F5F7` fg, `#1C1C1E` titlebar, `#64A8FF` cursor/blue, opaque `1.0`).

### Scripts
- [11-terminal-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/11-terminal-install.sh) — Package install only (interactive `[y/N]`, zero `-y`, blocks removals, skips installed).
- [11-terminal-configure.sh](file:///home/mahdi/Ubuntu-Setup/scripts/11-terminal-configure.sh) — Non-root user config (timestamped backup, managed `.zshrc` block, Starship TOML, Ptyxis palette + **separate** `HellsKitchen Dev` profile preserving original profile & `Ctrl+C/V/A` shortcuts).
- [11-terminal-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/11-terminal-verify.sh) — Read-only verification + median-of-10 local startup benchmark (`bash` vs `zsh`).
- [11-terminal-rollback.sh](file:///home/mahdi/Ubuntu-Setup/scripts/11-terminal-rollback.sh) — Restores only project-managed changes (keeps Bash and installed packages intact).

---

## 4. Startup Performance Results

- **Sandbox baseline (`bash -i -c exit`, empty sandbox rc, 10 runs):** median **`2.4 ms`** (`min 2.3 ms`, `max 3.4 ms`).
- **Host comparison (`bash` vs configured `zsh`):** Will be measured live by `./scripts/11-terminal-verify.sh` right after host installation/configuration.

---

## 5. Exact Host Terminal Commands

```bash
# 1. Install packages from official Ubuntu 26.04 repos (interactive approval)
/home/mahdi/Ubuntu-Setup/scripts/11-terminal-install.sh

# 2. Apply user-level Zsh, Starship & Ptyxis Dev profile (NO sudo!)
/home/mahdi/Ubuntu-Setup/scripts/11-terminal-configure.sh

# 3. Verify configs, Ptyxis settings, preserved shortcuts & startup speed
/home/mahdi/Ubuntu-Setup/scripts/11-terminal-verify.sh

# 4. Test Zsh interactively BEFORE changing default login shell
zsh
# (Verify prompt, completion, autosuggestions, highlighting, ll, gs, rg, fzf, z, bat, btop)

# 5. OPTIONAL — Only after confirming Zsh works cleanly:
chsh -s "$(command -v zsh)"
```

*(Note: The `HellsKitchen Dev` Ptyxis profile already opens `/usr/bin/zsh` directly without changing your system login shell!)*

---

## 6. Rollback Instructions

```bash
# Restore original ~/.zshrc, ~/.config/starship.toml, Ptyxis palette, default profile & remove dev profile
/home/mahdi/Ubuntu-Setup/scripts/11-terminal-rollback.sh

# If you later switched login shell via chsh, revert to Bash anytime:
chsh -s /bin/bash
```

---

## 7. Next Phase Boundary

Stopped cleanly before GitHub authentication (`gh`) and programming environment installation (`uv`, `python3-venv`, `nodejs` LTS, `npm`).
