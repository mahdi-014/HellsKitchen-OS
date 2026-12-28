# Routine Maintenance Guide — HellsKitchen OS

Lightweight, predictable upkeep — **no bloated cleaners, no random kernel tweaks, no `apt autoremove` blindly!**

| Frequency | Task | Command / Action |
| :--- | :--- | :--- |
| **Automatic** | Security updates | `unattended-upgrades` (already enabled; watches `intel-microcode` & kernel fixes for GDS/MMIO) |
| **Automatic** | SSD TRIM | `fstrim.timer` (already enabled weekly) |
| **Weekly / Bi-weekly** | Routine APT check | `sudo apt update && sudo apt upgrade` *(never blind `apt autoremove` — `libflashrom1`/`libftdi1-2`/`libjcat1` serve `fwupd`!)* |
| **Monthly** | Manual-update apps | Check newer official releases for **`/opt/antigravity-ide`** (update via `19-ide-repair.sh`), **`~/.local/opt/telegram`**, and **`~/.local/bin/obscura`** |
| **Monthly** | Health quick-check | `./scripts/19-final-audit.sh` *(watch failed units, disk free, PSI, GNOME logs)* |
| **End of semester** | Backup refresh | `./scripts/20-backup.sh --apply` + encrypted private backup to external drive + `sudo timeshift --create --comments "HellsKitchen-Semester-Backup" --tags O` |
| **Before major upgrades** | Recovery gate | Create Timeshift snapshot + verify latest `portable-*.tar.gz` before upgrading Ubuntu LTS |

### What NOT to Do
- Never run `sudo apt autoremove` without reviewing reverse-dependencies (`fwupd`).
- Never clear browser profiles/cookies/auth sessions or `~/Ubuntu-Setup/backups/`.
- Never disable AppArmor, UFW, or CPU security mitigations.
- Never run superseded scripts (`14-antigravity-ide-{install,fix}.sh`, `14-ai-{dock,shortcuts}.sh`, `15-shortcuts.sh`, `19-window-controls.sh`).
