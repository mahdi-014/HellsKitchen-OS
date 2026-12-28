# Cleanup Recommendation Matrix — Phase 19E

**Legend:** **A** = Safe cleanup candidate *after host verification* · **B** = Optional cleanup · **C** = Keep · **D** = Protected / Essential · **E** = Requires further investigation.  
*Zero deletions performed. Never clear browser cache, cookies, auth sessions, rollback backups, or Timeshift snapshots.*

| Class | Exact Target | Purpose | Size | Reclaimable | Runtime Impact | Removal Risk | Dependencies | Recovery Method |
| :---: | :--- | :--- | :---: | :---: | :---: | :---: | :--- | :--- |
| **A** *(verify first)* | `~/.local/opt/antigravity-ide` | Old user-writable IDE copy superseded by `/opt/antigravity-ide` | Verify on host (~400–700 MB est.) | ~400–700 MB | None | Low *(ONLY after `19-final-audit.sh` confirms 0 running procs / launchers / PATH / symlinks!)* | None active (replaced by `/opt/antigravity-ide`) | Re-extract official tarball if ever needed |
| **B** | Known downloaded `.deb`/`.tar.*` installers in `~/Downloads` | One-time installation archives already installed | Verify on host | Varies | None | Low | None (keep if archiving offline!) | Re-download from official vendor URL |
| **B** | Disabled old Snap revisions (`snap list --all`) | Previous Snap rollback copies | Inside `1.7G` snap dir | Small–moderate | None | Low | Active Snap revision stays intact | Snap auto-refreshes latest channel |
| **B** | `/var/cache/apt/archives` (`apt clean`) | Cached `.deb` packages | `241M` | ~`241M` | None | Low | None (411 GB+ free — unnecessary today!) | Re-fetched by `apt` automatically |
| **C** | `libflashrom1`, `libftdi1-2`, `libjcat1` (`autoremove` candidates) | Reverse-dependencies of **`fwupd`** / **`libfwupd3`** | Small (<5 MB) | Negligible | None | **Medium — breaks/degrades firmware update & signature checks!** | `fwupd`, `libfwupd3` | `sudo apt install fwupd` |
| **C** | `~/Ubuntu-Setup/logs/` | Historical diagnostic & benchmark records | `144K` | Negligible | None | Low (loses project history) | Audit trail | Back up with repo |
| **C** | `/var/log/journal` | Current & recent system logs | `17M` | Negligible | None | Low (loses debug history) | `systemd-journald` | Recreates automatically |
| **D** | `~/Ubuntu-Setup/backups/` | All Phase 01–19D targeted rollback backups & SHA-256 manifests | `452K` | Do not touch | None | **High — destroys rollback ability** | All `*-rollback.sh` scripts | None if deleted |
| **D** | Timeshift snapshot `2026-12-26_22-07-48` | Full `RSYNC` pre-customization system baseline | Check via `sudo timeshift --list` | Do not touch | None | **Critical — destroys OS baseline recovery** | Timeshift | None if deleted |
| **D** | `/opt/Antigravity/`, `/opt/antigravity-ide/`, `/etc/apparmor.d/antigravity-*` | Working Antigravity App + IDE + AppArmor `userns` profiles | Protected `/opt` | Do not touch | Breaks AI workflow | Critical | `Super+Shift+A/I`, Dock | Reinstall via APT / `19-ide-repair.sh` |
| **D** | Browser profiles, auth sessions, cookies, `~/Development`, `~/AI-Workspace`, `~/Documents/Mahdi-Knowledge-Base` | User data, projects & active logins | Protected | Do not touch | Data/session loss | Critical | All daily apps | External backup (Phase 20) |
| **E** | `hellskitchen-{whatsapp,gemini}.desktop` (`NoDisplay=true`) | Retired URL-mode backups kept for Phase 19B.2 rollback | `<4 KB` | Negligible | None | Low | `19-webapp-rollback.sh` | Restored by rollback script |

> **Recommendation:** With **`> 400 GB` free**, aggressive cleanup is unnecessary. The **only** genuinely worthwhile cleanup candidate after running [19-final-audit.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-final-audit.sh) is the old `~/.local/opt/antigravity-ide` directory (once zero active references are confirmed) and any large superseded installer archives you no longer need in `~/Downloads/`. **Do NOT run `sudo apt autoremove`.**
