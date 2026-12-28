# External Offline Backup Guide — HellsKitchen OS

**Why essential:** Your Timeshift snapshots (`RSYNC` on `ext4` `/dev/sda2`) live on the **same internal SSD** as Ubuntu. If the SSD fails, is stolen, or is accidentally formatted, same-disk snapshots are lost too.

---

## 1. Recommended Drive Requirements
- **Capacity:** ≥ `64 GB` USB 3.x SSD/flash drive (≥ `256 GB` if archiving media/projects long-term).
- **Filesystem:** `ext4` (Linux permissions/symlinks preserved cleanly) or LUKS-encrypted `ext4` (**recommended!**).
- **Label:** e.g. `HELLSKITCHEN_BACKUP`.
- **Keep offline** (unplugged after backup) for ransomware/accidental-deletion protection.

## 2. What to Copy onto the External Drive
1. **`Ubuntu-Setup/`** repository (scripts, docs, manifests, `recovery/`).
2. Latest verified **`backups/portable-<stamp>.tar.gz`** + **`.sha256`** file.
3. Encrypted **`hellskitchen-private-<stamp>.tar.zst.gpg`** + **`.sha256`** file ([PRIVATE_DATA_BACKUP.md](file:///home/mahdi/Ubuntu-Setup/docs/PRIVATE_DATA_BACKUP.md)).
4. *(Optional)* Copies of verified official offline installers (`onlyoffice`, `obsidian`, `localsend`, `telegram`, `antigravity-ide` tarball) + their SHA-256 sums.

## 3. Safe Sync Command (Example)
```bash
DEST="/media/$USER/HELLSKITCHEN_BACKUP/HellsKitchen-OS"
mkdir -p "$DEST"
rsync -avh --progress ~/Ubuntu-Setup/ "$DEST/Ubuntu-Setup/"
sync
```
Verify checksums on the external drive after copying:
```bash
cd "$DEST/Ubuntu-Setup/backups" && sha256sum -c portable-*.tar.gz.sha256
```

## 4. Cadence
- **Before major Ubuntu/kernel/desktop changes:** Run `20-backup.sh --apply` + `sudo timeshift --create`.
- **Monthly / end of semester:** Refresh encrypted private data backup to external drive + verify checksums.
- **Keep 3-2-1 in mind:** 3 copies, 2 media types, 1 offline/offsite encrypted copy.
