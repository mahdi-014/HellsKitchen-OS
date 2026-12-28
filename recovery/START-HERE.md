# START HERE — HellsKitchen OS Portable Recovery Archive

This archive is a **self-contained configuration & recovery toolkit** (not a bundled offline software installer — large `.deb`/`.tar.gz` apps are fetched from official vendor URLs listed in `recovery/manifests/applications.json`).

---

## Run Standalone From Inside This Extracted Archive

*(No dependency on the original `Ubuntu-Setup` folder!)*

```bash
./recovery/setup.sh --audit
./recovery/setup.sh --dry-run
./recovery/setup.sh --verify
```

---

## Restoration Order & Requirements

| Step | Action | Internet? | `sudo`? | GNOME Session? | Manual Auth? | Hardware Decision? |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: |
| 1 | Install fresh Ubuntu `26.04.1 LTS` + updates | Yes | Yes | No | No | Disk/EFI |
| 2 | Verify this archive: `./scripts/20-backup-verify.sh <archive.tar.gz>` | No | No | No | No | No |
| 3 | Install curated packages (`./recovery/setup.sh --applications`) | Yes | Yes | No | No | GPU (`Intel` VA-API) |
| 4 | Install official desktop apps (Brave, ChatGPT, Antigravity App/IDE, ONLYOFFICE, Obsidian, LocalSend, Telegram, Obscura) | Yes | Yes | No | No | `AppArmor userns` on IDE |
| 5 | Apply approved settings: `./recovery/setup.sh --desktop --terminal --input --apply` *(user confirmation)* | No | No | **Yes** | No | No |
| 6 | Restore portable configs + wallpaper: `./recovery/setup.sh --restore-config --backup . --apply` | No | No | **Yes** (wallpaper URI) | No | Keep `monitors.xml` opt-in! |
| 7 | Sign in manually: Brave, ChatGPT, Antigravity App/IDE, Obsidian, Telegram, `gh auth login` | Yes | No | Yes | **Yes** | No |
| 8 | Reinstall WhatsApp & Gemini PWAs in Brave (*Menu → Cast, save, and share → Install page as app*) | Yes | No | Yes | **Yes** | Dynamic app ID |
| 9 | Restore private data separately from encrypted external drive (`docs/PRIVATE_DATA_BACKUP.md`) | No | No | No | **Passphrase** | No |
| 10 | Enable UFW (`default deny incoming`, `allow outgoing`, `low` log) | No | Yes | No | No | LAN LocalSend rule? |

## Key Guides Inside `docs/`
- `FINAL_CONFIGURATION.md` · `FRESH_INSTALL_GUIDE.md` · `BACKUP_GUIDE.md`
- `DISASTER_RECOVERY.md` · `PRIVATE_DATA_BACKUP.md` · `EXTERNAL_BACKUP_GUIDE.md` · `MAINTENANCE_GUIDE.md`
