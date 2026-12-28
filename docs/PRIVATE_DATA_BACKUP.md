# Private Data Encrypted Backup Guide — Phase 20A

**Strictly separate from portable config backups!**  
Covers: `~/Development`, `~/AI-Workspace`, `~/Documents` *(incl. `Mahdi-Knowledge-Base` Obsidian vault)*, and `~/Pictures`.

- Uses built-in **`gpg`** (`AES256` symmetric encryption — already installed at `/usr/bin/gpg`!).
- **Interactive passphrase prompt ONLY** — never put passphrases inside scripts, command arguments, logs, or environment variables!
- **Do NOT upload unencrypted archives to cloud storage or GitHub.**

---

## 1. Create Encrypted Private Backup (Run Manually When Ready)

```bash
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="/media/$USER/<EXTERNAL_DRIVE>/hellskitchen-private-${STAMP}.tar.zst.gpg"

# Archive user-selected directories & encrypt interactively (prompts for passphrase twice!)
tar --exclude='**/node_modules' \
    --exclude='**/.venv' \
    --exclude='**/__pycache__' \
    --exclude='**/.cache' \
    -C "$HOME" -cf - Development AI-Workspace Documents Pictures \
  | zstd -T0 -3 \
  | gpg --symmetric --cipher-algo AES256 --output "$OUT"

# Save integrity checksum next to encrypted archive
sha256sum "$OUT" > "${OUT}.sha256"
```
*(If `zstd` is absent, replace `zstd -T0 -3` with `gzip -6` and rename `.tar.zst.gpg` → `.tar.gz.gpg`.)*

## 2. Verify Encrypted Archive (Without Overwriting Live Files!)
```bash
sha256sum -c "${OUT}.sha256"
gpg --decrypt "$OUT" | zstd -d | tar -tf - | head -n 40
```

## 3. Restore Private Data (Into a Safe Temp Dir First!)
```bash
mkdir -p ~/Restore-Check
gpg --decrypt "$OUT" | zstd -d | tar -xf - -C ~/Restore-Check
# Inspect ~/Restore-Check, then copy back only what you need!
```

## 4. Obsidian Vault Tip
Ensure Obsidian is closed before archiving so `Mahdi-Knowledge-Base/` Markdown files and attachments are consistent (zero `.obsidian` lock races). Store your encryption passphrase separately in a trusted password manager or physical paper backup.
