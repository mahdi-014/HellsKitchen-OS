# Disaster Recovery & Live USB Guide — HellsKitchen OS

Same-disk Timeshift snapshots recover from broken updates, bad drivers, or config mistakes — they **cannot** survive physical SSD failure. Keep an external copy ([EXTERNAL_BACKUP_GUIDE.md](file:///home/mahdi/Ubuntu-Setup/docs/EXTERNAL_BACKUP_GUIDE.md)).

---

## Scenario 1 — Broken Setting / Extension (System Still Boots)
1. Use the matching per-phase rollback script (e.g., `19-window-management-rollback.sh`, `19-focus-indicator.sh --rollback`, `19-input-rollback.sh`, `19-files-rollback.sh`, `19-app-grid-rollback.sh`, `19-ide-rollback.sh`).
2. Or restore a specific extension: `gnome-extensions disable <uuid>`.

## Scenario 2 — Bad Package / Kernel / Driver Update (Still Boots or Recovery Menu)
1. Reboot → hold **`Shift`** / **`Esc`** → GRUB → select an older kernel if needed.
2. Restore the last clean Timeshift snapshot:
   ```bash
   sudo timeshift --list
   sudo timeshift --restore --snapshot 'HellsKitchen-Final-Stable'
   ```
   *(Review target device carefully! Do not restore over a different disk.)*

## Scenario 3 — OS Will Not Boot (Live USB Recovery)
1. Boot an **Ubuntu `26.04.1 LTS` Live USB** (*Try Ubuntu*).
2. Install Timeshift inside the Live session: `sudo apt update && sudo apt install timeshift`.
3. Open Timeshift → **RSYNC** → select your internal root partition (verify UUID/size via `lsblk -f`, typically `/dev/sda2`).
4. Pick **`HellsKitchen-Final-Stable`** (or baseline **`2026-12-26_22-07-48`**) → **Restore** → confirm bootloader/fstab options match → reboot.

## Scenario 4 — Total SSD Failure / New Laptop
1. Install fresh SSD and Ubuntu `26.04.1 LTS`.
2. Follow [FRESH_INSTALL_GUIDE.md](file:///home/mahdi/Ubuntu-Setup/docs/FRESH_INSTALL_GUIDE.md) using your external offline backup drive.
3. Decrypt and restore personal projects/docs separately ([PRIVATE_DATA_BACKUP.md](file:///home/mahdi/Ubuntu-Setup/docs/PRIVATE_DATA_BACKUP.md)).
4. **Never** copy `hardware/monitors.xml` or Intel GPU packages onto different hardware blindly.
