#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A Independent Component Rollback (Non-Root)
# Usage:
#   ./19-window-controls-rollback.sh --position-only [--dry-run]
#   ./19-window-controls-rollback.sh --colors-only   [--dry-run]
#   ./19-window-controls-rollback.sh --all           [--dry-run]
# Removes ONLY project-managed CSS blocks — preserves subsequent user edits!
set -euo pipefail

MODE="all"
DRY_RUN=0
for arg in "$@"; do
  case "${arg}" in
    --position-only) MODE="position" ;;
    --colors-only)   MODE="colors" ;;
    --all)           MODE="all" ;;
    --dry-run)       DRY_RUN=1 ;;
    *) echo "Unknown argument: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"
MANAGED_NAME="hellskitchen-window-controls.css"
MARK_START="/* >>> HellsKitchen Phase 19A Window Controls >>> */"
MARK_END="/* <<< HellsKitchen Phase 19A Window Controls <<< */"

if [[ "${MODE}" == "all" || "${MODE}" == "position" ]]; then
  PTR="${BACKUP_ROOT}/phase19a-position-latest.path"
  if [[ -f "${PTR}" ]]; then
    STATE="$(cat "${PTR}")"
    if [[ -f "${STATE}" ]]; then
      IFS=$'\t' read -r kind orig < "${STATE}"
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] Position rollback: ${kind} -> ${orig}"
      elif [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
        if [[ "${kind}" == "UNSET" ]]; then
          gsettings reset org.gnome.desktop.wm.preferences button-layout
          echo "RESET button-layout -> default"
        else
          gsettings set org.gnome.desktop.wm.preferences button-layout "${orig}"
          echo "RESTORED button-layout -> ${orig}"
        fi
        rm -f "${PTR}"
      else
        echo "WARN: DBUS_SESSION_BUS_ADDRESS unset — skipped live button-layout restore."
      fi
    fi
  else
    echo "INFO: No Phase 19A position backup pointer found."
  fi
fi

remove_managed_css() {
  local ver="$1"
  local dir="${HOME}/.config/gtk-${ver}.0"
  local managed="${dir}/${MANAGED_NAME}"
  local gtkcss="${dir}/gtk.css"

  if [[ -f "${managed}" ]]; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] REMOVE ${managed}"
    else
      rm -f "${managed}"
      echo "REMOVED ${managed}"
    fi
  fi

  if [[ -f "${gtkcss}" ]] && grep -qF "${MARK_START}" "${gtkcss}"; then
    if [[ "${DRY_RUN}" -eq 1 ]]; then
      echo "[DRY-RUN] Strip managed @import block from ${gtkcss} (preserving unrelated user CSS)"
    else
      python3 - "${gtkcss}" "${MARK_START}" "${MARK_END}" <<'PY'
import os, sys
path, start, end = sys.argv[1], sys.argv[2], sys.argv[3]
lines = open(path, encoding="utf-8").read().splitlines(True)
out, inside = [], False
for line in lines:
    s = line.strip()
    if s == start:
        inside = True; continue
    if inside and s == end:
        inside = False; continue
    if not inside:
        out.append(line)
remaining = "".join(out).strip()
if remaining:
    open(path, "w", encoding="utf-8").write(remaining + "\n")
    print(f"STRIPPED managed block (preserved user CSS): {path}")
elif os.path.islink(path):
    open(path, "w", encoding="utf-8").write("")
    print(f"STRIPPED managed block (preserved empty symlink): {path}")
else:
    os.remove(path)
    print(f"REMOVED empty managed-only file: {path}")
PY
    fi
  fi
}

if [[ "${MODE}" == "all" || "${MODE}" == "colors" ]]; then
  remove_managed_css "3"
  remove_managed_css "4"
fi

echo "Phase 19A rollback complete. Reopen GTK apps to reflect reverted controls."
