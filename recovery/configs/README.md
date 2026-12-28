# Staged Portable Configs (`recovery/configs/`)

Do **not** commit personal configs, secrets, tokens, or browser data here.  
`scripts/20-backup.sh` writes timestamped allowlisted backups into `backups/portable-<stamp>/` (outside git tracking where applicable) with `SHA256SUMS` and `manifest.json`.
