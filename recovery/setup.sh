#!/usr/bin/env bash
# HellsKitchen OS — Portable Recovery & Reinstallation Entry Point
# Default execution is READ-ONLY. Modifications require explicit --apply.
# Detects $USER and $HOME dynamically (zero hardcoded usernames/paths!).
#
# Usage:
#   ./recovery/setup.sh --audit
#   ./recovery/setup.sh --dry-run
#   ./recovery/setup.sh --desktop        [--apply]
#   ./recovery/setup.sh --terminal       [--apply]
#   ./recovery/setup.sh --applications
#   ./recovery/setup.sh --input          [--apply]
#   ./recovery/setup.sh --restore-config --backup <dir-or-tar.gz> [--apply] [--include-monitors]
#   ./recovery/setup.sh --verify
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MODE=""
DO_APPLY=0
BACKUP_PATH=""
INCLUDE_MONITORS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --audit)            MODE="audit"; shift ;;
    --dry-run)          MODE="dry-run"; DO_APPLY=0; shift ;;
    --desktop)          MODE="desktop"; shift ;;
    --terminal)         MODE="terminal"; shift ;;
    --applications)     MODE="applications"; shift ;;
    --input)            MODE="input"; shift ;;
    --restore-config)   MODE="restore-config"; shift ;;
    --verify)           MODE="verify"; shift ;;
    --apply)            DO_APPLY=1; shift ;;
    --backup)           BACKUP_PATH="${2:-}"; shift 2 ;;
    --include-monitors) INCLUDE_MONITORS=1; shift ;;
    -h|--help)          sed -n '2,14p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

[[ -z "${MODE}" ]] && MODE="dry-run"

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Run recovery/setup.sh as your NORMAL user (${USER:-non-root}), NOT root." >&2
  exit 1
fi

echo "HellsKitchen OS Recovery — User: ${USER:-$(id -un)} | Home: ${HOME} | Mode: ${MODE} | Apply: ${DO_APPLY}"

case "${MODE}" in
  audit)
    "${REPO_ROOT}/scripts/20-recovery-audit.sh"
    ;;
  dry-run)
    echo ""
    echo "=== Dry-Run Preview of All Approved Modules (Zero Changes Made) ==="
    "${SCRIPT_DIR}/modules/desktop.sh" --dry-run
    echo ""
    "${SCRIPT_DIR}/modules/terminal.sh" --dry-run
    echo ""
    "${SCRIPT_DIR}/modules/applications.sh"
    echo ""
    "${SCRIPT_DIR}/modules/input.sh" --dry-run
    ;;
  desktop)
    if [[ "${DO_APPLY}" -eq 1 ]]; then
      "${SCRIPT_DIR}/modules/desktop.sh" --apply
    else
      "${SCRIPT_DIR}/modules/desktop.sh" --dry-run
    fi
    ;;
  terminal)
    if [[ "${DO_APPLY}" -eq 1 ]]; then
      "${SCRIPT_DIR}/modules/terminal.sh" --apply
    else
      "${SCRIPT_DIR}/modules/terminal.sh" --dry-run
    fi
    ;;
  applications)
    "${SCRIPT_DIR}/modules/applications.sh"
    ;;
  input)
    if [[ "${DO_APPLY}" -eq 1 ]]; then
      "${SCRIPT_DIR}/modules/input.sh" --apply
    else
      "${SCRIPT_DIR}/modules/input.sh" --dry-run
    fi
    ;;
  restore-config)
    ARGS=()
    [[ -n "${BACKUP_PATH}" ]] && ARGS+=(--backup "${BACKUP_PATH}")
    [[ "${DO_APPLY}" -eq 1 ]] && ARGS+=(--apply) || ARGS+=(--dry-run)
    [[ "${INCLUDE_MONITORS}" -eq 1 ]] && ARGS+=(--include-monitors)
    "${SCRIPT_DIR}/modules/restore-config.sh" "${ARGS[@]}"
    ;;
  verify)
    "${SCRIPT_DIR}/tests/test-recovery.sh"
    ;;
esac
