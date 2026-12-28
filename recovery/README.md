# HellsKitchen OS — Portable Recovery System (`recovery/`)

Modular, credential-safe, hardware-portable entry point for restoring the final approved HellsKitchen OS configuration (through Phase 19E) on Ubuntu `26.04.1 LTS` / GNOME `50` Wayland.

## Quick Usage (Default Is Read-Only!)

```bash
cd "$(dirname "$0")/.."   # repo root
./recovery/setup.sh --audit
./recovery/setup.sh --dry-run
./recovery/setup.sh --verify

# Explicit modification modes (require --apply!):
./recovery/setup.sh --desktop --apply
./recovery/setup.sh --terminal --apply
./recovery/setup.sh --input --apply
./recovery/setup.sh --applications        # prints curated install plan & official sources
./recovery/setup.sh --restore-config --backup <path-to-portable-backup> --apply
```

- **Zero hardcoded `/home/mahdi`** — detects `$USER` and `$HOME` dynamically.
- **Allowlist-only modules** (`manifests/modules.json`) — never executes superseded Phase 08–19A scripts!
- **Hardware-specific `monitors.xml`** is backed up separately and **never** auto-restored on different hardware.
- **Zero credentials** copied into portable archives (`manifests/exclusions.txt`).

## Automated Isolated Tests
```bash
./recovery/tests/test-recovery.sh
```
Tests recovery in an isolated temporary `$HOME` — **not** a substitute for a real fresh-Ubuntu restoration test.
