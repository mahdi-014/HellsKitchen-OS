# Scripts Index — HellsKitchen OS

All scripts live in `scripts/` so internal paths and `scripts/20-backup.sh` remain intact. Most scripts support `--dry-run`, `--apply`, `--verify`, and `--rollback` (check `--help` or script headers before running).

> **Note:** Scripts marked **Superseded** are kept strictly for historical reference — **do not rerun them**.

---

## Core Phases (08 → 22)

| Phase | Purpose | Scripts |
| :--- | :--- | :--- |
| **08 — Desktop Native** | Core GNOME 50 settings (`HYBRID — GRAPHITE FOCUS + BLUE GLASS`), fonts, dark mode, dock basics | `08-desktop-native.sh`, `08-desktop-verify.sh`, `08-desktop-rollback.sh` |
| **09 — Visual Assets & Glass** | Papirus-Dark icons, Bibata cursor, Blur My Shell v81 static glass (panel + dock only) | `09-visual-assets.sh`, `09-glass-effects.sh`, `09-visual-verify.sh`, `09-visual-rollback.sh` |
| **10 — Keyboard Productivity** | Native GNOME shortcuts (`Super+Enter/E/B/H/Shift+S`) & search configuration | `10-productivity.sh`, `10-productivity-verify.sh`, `10-productivity-rollback.sh` |
| **11 — Developer Terminal** | Ptyxis + Zsh + Starship + zoxide + fzf + ripgrep + bat + btop (Bash stays login `$SHELL`) | `11-terminal-install.sh`, `11-terminal-configure.sh`, `11-terminal-verify.sh`, `11-terminal-rollback.sh` |
| **12 — Git & GitHub** | `git`, `gh`, safe global config, interactive local identity, verification | `12-git-install.sh`, `12-git-configure.sh`, `12-git-identity.sh`, `12-git-verify.sh`, `12-git-rollback.sh` |
| **13 — Programming Stack** | **Deferred (on-demand policy)** — kept ready for future C/C++/Python/Node setup | `13-dev-install.sh`, `13-dev-configure.sh`, `13-dev-verify.sh`, `13-dev-rollback.sh`, `new-project.sh` |
| **14 — AI Apps & Obscura** | Brave, ChatGPT Desktop, Gemini, Obscura, AI Workspace prompts, verify & rollback | `14-brave-install.sh`, `14-chatgpt-install.sh`, `14-gemini-setup.sh`, `14-obscura-install.sh`, `14-obscura-verify.sh`, `14-ai-workspace.sh`, `14-ai-verify.sh`, `14-ai-rollback.sh` |
| **15 — Daily Applications** | ONLYOFFICE, Obsidian (+ vault), VLC, GNOME Sushi, LocalSend, Telegram, WhatsApp | `15-app-audit.sh`, `15-office-install.sh`, `15-obsidian-install.sh`, `15-obsidian-vault.sh`, `15-vlc-sushi-install.sh`, `15-localsend-install.sh`, `15-telegram-install.sh`, `15-whatsapp-setup.sh`, `15-clipboard-setup.sh`, `15-app-verify.sh`, `15-app-rollback.sh` |
| **16 — Bangla Support** | `ibus-avro` phonetic typing + `Noto Sans/Serif Bengali` verification | `16-bangla-audit.sh`, `16-bangla-install.sh`, `16-bangla-configure.sh`, `16-bangla-verify.sh`, `16-bangla-rollback.sh` |
| **17 — Performance & Battery** | Read-only CPU, RAM, PSI, battery, storage & idle profiling | `17-performance-audit.sh`, `17-performance-monitor.sh`, `17-idle-diagnostics.sh`, `17-battery-audit.sh`, `17-storage-audit.sh`, `17-performance-verify.sh` |
| **18 — Security & UFW** | Security audit, minimal UFW hardening (deny in / allow out), CPU GDS check | `18-security-audit.sh`, `18-firewall.sh`, `18-firewall-verify.sh`, `18-firewall-rollback.sh`, `18-cpu-security-check.sh` |
| **19A — Multitasking & Controls** | Diagnostics, smart window placement, Dock `minimize-or-previews`, focus border, rendering A/B tests | `19-window-diagnostics.sh`, `19-window-management.sh`, `19-window-management-verify.sh`, `19-window-management-rollback.sh`, `19-focus-indicator.sh`, `19-rendering-diagnostics.sh`, `19-animation-test.sh`, `19-window-controls-verify.sh`, `19-window-controls-rollback.sh` |
| **19A.4 — Antigravity IDE Repair** | Least-privilege `/opt/antigravity-ide` + AppArmor `userns` (`chrome-sandbox 0755`) | `19-ide-diagnostics.sh`, `19-ide-repair.sh`, `19-ide-verify.sh`, `19-ide-rollback.sh` |
| **19B / 19B.2 — App Grid & PWAs** | Native GNOME app folders, WhatsApp/Gemini/YouTube/Facebook Brave `--app-id=` PWAs | `19-app-grid-audit.sh`, `19-app-grid.sh`, `19-app-icons.sh`, `19-app-grid-verify.sh`, `19-app-grid-rollback.sh`, `19-webapp-audit.sh`, `19-webapp-integration.sh`, `19-webapp-verify.sh`, `19-webapp-rollback.sh`, `19b-social-webapps.sh` |
| **19C — Nautilus File Manager** | Workspace sidebar bookmarks & native preferences | `19-files-audit.sh`, `19-files-configure.sh`, `19-files-verify.sh`, `19-files-rollback.sh` |
| **19D — Touchpad & Input** | FocalTech clickpad tuning (`fingers`, `adaptive`, natural scroll, DWT) | `19-input-audit.sh`, `19-input-configure.sh`, `19-input-verify.sh`, `19-input-rollback.sh` |
| **19E — Final Audit** | Consolidated read-only system audit | `19-final-audit.sh` |
| **19H — Clipboard History** | `clipboard-history@manouchehr` (`Super+V`, preserves `Super+M`, zero cache backup) | `19h-audit.sh`, `19h-clipboard-apply.sh`, `19h-verify.sh`, `19h-rollback.sh` |
| **20 — Backup & Recovery** | Self-contained portable backup, schema-aware dconf export & verification | `20-recovery-audit.sh`, `20-backup.sh`, `20-backup-verify.sh` |
| **21 — WhiteSur Icons & Cursors** | Option A user-level `WhiteSur-dark` + `WhiteSur-cursors` (`24px`, no GTK override) | `21-whitesur-icons-apply.sh`, `21-whitesur-icons-verify.sh`, `21-whitesur-icons-rollback.sh` |
| **22 — Zero-Clutter LaTeX** | Redirects all LaTeX aux files to `/tmp/latex-aux-...` for Antigravity IDE | `22-latex-clean-setup.sh` |
| **Wi-Fi Optimization** | Live Intel AC 9462 diagnostics & reversible power-save-off drop-ins | `wifi-diagnose.sh`, `wifi-optimize.sh` |

---

## Superseded Scripts (Historical Only — Do Not Rerun)

- `14-antigravity-ide-install.sh`, `14-antigravity-ide-fix.sh` — replaced by `19-ide-repair.sh` (Phase 19A.4)
- `14-ai-dock.sh`, `14-ai-shortcuts.sh`, `15-shortcuts.sh` — superseded by later Phase 19B.2 / final Dock & shortcut layout
- `19-window-controls.sh` — custom GTK traffic-light CSS removed; native right-side `:minimize,maximize,close` approved
