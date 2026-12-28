# Fresh Ubuntu Reinstallation Guide — HellsKitchen OS

Rebuilds your workstation cleanly on Ubuntu `26.04.1 LTS` (or future LTS after checking GNOME compatibility) using **only** allowlisted modules — never executing superseded historical scripts.

---

## 1. Prerequisites
1. Fresh Ubuntu `26.04.1 LTS` (`x86_64`), initial `sudo apt update && sudo apt upgrade`.
2. Copy your verified `Ubuntu-Setup` repo + `portable-<stamp>.tar.gz` + `.sha256` from your external drive.
3. Verify the portable backup **before** restoring anything:
   ```bash
   ./scripts/20-backup-verify.sh backups/portable-<stamp>.tar.gz
   ```

## 2. Step-by-Step Rebuild Order
```bash
# 1. Inspect system readiness & curated app checklist (read-only)
./recovery/setup.sh --audit
./recovery/setup.sh --applications

# 2. Install essential APT packages shown by --applications (official repos only)
#    (Phase 13 dev stacks stay deferred until needed by a project!)

# 3. Install desktop apps from verified official sources (see manifests/applications.json)
#    - Brave, ChatGPT, Antigravity App (signed official APT repos)
#    - Antigravity IDE: use scripts/19-ide-repair.sh (AppArmor userns primary, NO auto setuid!)
#    - ONLYOFFICE, Obsidian, LocalSend (official .deb)
#    - VLC, GNOME Sushi (official APT)
#    - Telegram (official tarball -> ~/.local/opt/telegram)
#    - Obscura (official binary -> ~/.local/bin/obscura)

# 4. Apply approved desktop, terminal & touchpad settings (NO scaling override, NO traffic-light CSS!)
./recovery/setup.sh --dry-run
./recovery/setup.sh --desktop --apply
./recovery/setup.sh --terminal --apply
./recovery/setup.sh --input --apply

# 5. Restore portable configs (skips hardware-specific monitors.xml by default!)
./recovery/setup.sh --restore-config --backup backups/portable-<stamp>.tar.gz --dry-run
./recovery/setup.sh --restore-config --backup backups/portable-<stamp>.tar.gz --apply
# Only on IDENTICAL monitors/hardware, add --include-monitors.

# 6. Enable UFW firewall (review rules first)
sudo ./scripts/18-firewall.sh --apply
sudo ./scripts/18-firewall-verify.sh

# 7. Restore private data separately from encrypted external backup (PRIVATE_DATA_BACKUP.md)
```

## 3. Manual Post-Install Steps (Not Automated for Security)
- Sign in manually to **Brave**, **ChatGPT Desktop**, **Antigravity App**, **Antigravity IDE**, **Obsidian**, **Telegram**, and **`gh auth login`**.
- Reinstall **WhatsApp** & **Gemini** PWAs natively inside Brave (*Menu → Cast, save, and share → Install page as app*), then run `./scripts/19-webapp-integration.sh --apply --all`.
- Set display scaling manually in **Settings → Displays**.
- Re-enable Blur my Shell v50+ (static blur on top panel + dock ONLY) via Extension Manager if desired.
- Install **Intel VA-API** (`intel-media-va-driver-non-free`, `vainfo`, `mesa-utils`, `vulkan-tools`) **only** on Intel GPUs.
