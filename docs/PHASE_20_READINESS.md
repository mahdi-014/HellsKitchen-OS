# Phase 20 Readiness Audit — Backup & Recovery Automation

**Status:** Ready to design once host [19-final-audit.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-final-audit.sh) output and cleanup decisions are confirmed.  
*No backup archives created in Phase 19E.*

---

## 1. Readiness Matrix

| Capability | Current Status | Gap / Safeguard Needed in Phase 20 |
| :--- | :---: | :--- |
| **Final Timeshift snapshot** | Pre-customization baseline `2026-12-26_22-07-48` exists | Take a **second final snapshot** (`HellsKitchen-v1.0-Ready`) once Phase 19E cleanup finishes; verify via `sudo timeshift --list` |
| **User configuration backup** | Phase-specific backups in `backups/` (`452K`) | Consolidate into a single timestamped `final-config-<stamp>/` with full `dconf dump` (targeted), `bookmarks`, `.zshrc`, `starship.toml`, `git` non-secret config, `.desktop` launchers, icons, and `SHA256SUMS` |
| **Application inventory** | Baseline manifests exist (`backups/baseline-*`) | Refresh `apt-mark showmanual`, `dpkg-query`, `snap list --all`, `/opt` inventory, and `gnome-extensions list --enabled` |
| **Portable install scripts** | 95 scripts in `scripts/` (some historical superseded!) | Mark superseded scripts clearly (or create a single safe **replay manifest** pointing ONLY to approved Phase 08–19D scripts — never `14-antigravity-ide-fix.sh` or `19-window-controls.sh`!) |
| **Selective restoration** | Per-phase `*-rollback.sh` scripts exist | Provide one unified interactive restore menu/doc mapping each component to its rollback |
| **Disaster recovery / Fresh reinstall** | Documented in `RECOVERY_PLAN.md` | Add concise `RESTORE_FROM_SCRATCH.md` covering Ubuntu 26.04.1 reinstall → repos → apps → configs → manual logins |
| **Private credential exclusion** | Enforced across all scripts so far | Explicitly enforce exclusion list in Phase 20 packager: `~/.ssh`, `~/.gnupg`, `~/.config/BraveSoftware`, `~/.config/chatgpt`, `~/.config/obsidian`, `~/.local/share/keyrings`, `.zsh_history`, `.env`, API tokens |
| **External offline backup** | **Not yet configured** *(same-disk Timeshift risk!)* | Document encrypted copy to external USB/SSD drive — same-disk snapshots cannot survive SSD failure |

---

## 2. Recommended Next Action
1. Run `/home/mahdi/Ubuntu-Setup/scripts/19-final-audit.sh` on your host.
2. Decide on any **Class A/B** cleanup items (e.g., removing `~/.local/opt/antigravity-ide` once zero active refs are confirmed).
3. Complete remaining manual interactive checks (Bangla GUI typing, PWA Dock grouping, physical touchpad gestures, LocalSend transfer if needed).
4. Approve starting **Phase 20 — Final Backup, Recovery & Reproducibility Automation**.
