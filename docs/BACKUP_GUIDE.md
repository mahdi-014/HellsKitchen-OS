# Backup Guide — HellsKitchen OS (Phase 20A)

Two strictly separate backup tiers keep credentials safe and recovery fast:
1. **Portable Workstation Backup** (`scripts/20-backup.sh`) — allowlist-only configs, sanitized Git config, manifests, inventories, visual assets, and **separated** `hardware/monitors.xml`. **Zero credentials or personal files.**
2. **Private Data Backup** ([PRIVATE_DATA_BACKUP.md](file:///home/mahdi/Ubuntu-Setup/docs/PRIVATE_DATA_BACKUP.md)) — separate encrypted archive of `~/Development`, `~/AI-Workspace`, `~/Documents` (incl. Obsidian vault), and `~/Pictures`.

Plus **Timeshift `RSYNC` OS snapshots** for instant system rollback on the internal `ext4` root.

---

## 1. Portable Configuration Backup Commands (No `sudo`)

```bash
# 1. Read-only recovery readiness audit
/home/mahdi/Ubuntu-Setup/scripts/20-recovery-audit.sh

# 2. Preview what will be archived (read-only)
/home/mahdi/Ubuntu-Setup/scripts/20-backup.sh --dry-run

# 3. Create timestamped portable backup + tar.gz + SHA256SUMS + extraction test
/home/mahdi/Ubuntu-Setup/scripts/20-backup.sh --apply

# 4. Verify integrity, archive safety & zero leaked credentials
/home/mahdi/Ubuntu-Setup/scripts/20-backup-verify.sh ~/Ubuntu-Setup/backups/portable-<stamp>.tar.gz
```

---

## 2. Final Timeshift Snapshot (Preserves Original Pre-Customization Snapshot!)
Keep **`2026-12-26_22-07-48`** (`HellsKitchen-Pre-Customization`), and create a new final on-demand snapshot:

```bash
sudo timeshift --check
sudo timeshift --create --comments "HellsKitchen-Final-Stable" --tags O
sudo timeshift --list
```

- **Included by Timeshift (`RSYNC`):** `/` system files, `/etc` (incl. UFW, AppArmor profiles), `/opt` (`Antigravity`, `antigravity-ide`), `/usr`, `/var` (excluding caches).
- **Excluded by Timeshift:** `/home` personal documents, `/swap.img`, `/tmp`, APT cache.

*(Never delete the pre-customization baseline snapshot automatically.)*

---

## 3. What Portable Backups Explicitly Exclude
Enforced by `recovery/manifests/exclusions.txt` and checked by `scripts/20-backup-verify.sh`:
SSH/GPG private keys, browser profiles, cookies, keyrings, `.zsh_history`/`.bash_history`, `.env` files, `.git-credentials`, `.netrc`, SQLite/auth DBs, personal conversations, and project folders.

---

## 4. Verification Honesty Note
`./recovery/tests/test-recovery.sh` verifies recovery in an **isolated temporary `$HOME`**, not a full fresh-Ubuntu reinstall on blank hardware.
