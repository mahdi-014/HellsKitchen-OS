#!/usr/bin/env bash
# HellsKitchen OS — Phase 13 Rollback Guide / Reference
# Never automatically uninstalls packages or deletes user projects.
set -euo pipefail

echo "=== Phase 13 Safe Rollback Information ==="
echo "Phase 13 does NOT modify system Python, Bash, Zsh, Starship, Git, audio, or desktop."
echo ""
echo "If you ever want to remove ONLY the packages added by Phase 13 (manual review!):"
echo "  sudo apt remove cmake ninja-build pkg-config python3-venv nodejs npm sqlite3"
echo ""
echo "To remove saved Phase 13 baseline manifests (optional):"
echo "  ls -la /home/mahdi/Ubuntu-Setup/backups/phase13-dev-*"
echo ""
echo "Existing projects under ~/Development/ and tools (gcc/g++/gdb/make/git/gh) are untouched."
