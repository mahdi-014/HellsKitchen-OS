#!/usr/bin/env bash
# HellsKitchen OS — Phase 09 Individual Component Rollback
# Usage:
#   ./09-visual-rollback.sh --assets [--dry-run]   # Icons, cursor, dock refinement only
#   ./09-visual-rollback.sh --glass  [--dry-run]   # Blur my Shell only
#   ./09-visual-rollback.sh --all    [--dry-run]   # Both
set -euo pipefail

TARGET=""
DRY_RUN=0
for arg in "$@"; do
  case "${arg}" in
    --assets|--glass|--all) TARGET="${arg}" ;;
    --dry-run) DRY_RUN=1 ;;
    *) echo "Unknown argument: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ -z "${TARGET}" ]]; then
  echo "Usage: $0 [--assets|--glass|--all] [--dry-run]" >&2
  exit 1
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside your active GNOME session." >&2
  exit 1
fi

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"

restore_state_file() {
  local ptr="$1" label="$2" schemadir="${3:-}"
  local gs_args=()
  [[ -n "${schemadir}" && -f "${schemadir}/gschemas.compiled" ]] && gs_args=(--schemadir "${schemadir}")

  if [[ ! -f "${ptr}" ]]; then
    echo "INFO: No ${label} state pointer found (${ptr}) — nothing to roll back."
    return 0
  fi
  local state_file
  state_file="$(cat "${ptr}")"
  if [[ ! -f "${state_file}" ]]; then
    echo "WARN: State file missing: ${state_file}"
    return 0
  fi

  echo "=== Rolling back ${label} from ${state_file} ==="
  local count=0
  while IFS=$'\t' read -r schema key mode value; do
    [[ -z "${schema}" || "${schema}" == \#* ]] && continue
    if [[ "${mode}" == "UNSET" ]]; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] RESET: ${schema}.${key}"
      else
        gsettings "${gs_args[@]}" reset "${schema}" "${key}"
        echo "RESET: ${schema}.${key} -> default"
      fi
    elif [[ "${mode}" == "EXPLICIT" ]]; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] RESTORE: ${schema}.${key} -> ${value}"
      else
        gsettings "${gs_args[@]}" set "${schema}" "${key}" "${value}"
        echo "RESTORED: ${schema}.${key} -> ${value}"
      fi
    fi
    count=$((count + 1))
  done < "${state_file}"
  echo "Processed ${count} keys for ${label}."
}

if [[ "${TARGET}" == "--assets" || "${TARGET}" == "--all" ]]; then
  restore_state_file "${BACKUP_DIR}/phase09-assets-latest.path" "Phase 09A (Assets & Dock)"
fi

if [[ "${TARGET}" == "--glass" || "${TARGET}" == "--all" ]]; then
  EXT_UUID="blur-my-shell@aunetx"
  SCHEMAS=""
  for c in "${HOME}/.local/share/gnome-shell/extensions/${EXT_UUID}/schemas" "/usr/share/gnome-shell/extensions/${EXT_UUID}/schemas"; do
    [[ -d "${c}" ]] && SCHEMAS="${c}" && break
  done
  restore_state_file "${BACKUP_DIR}/phase09-glass-latest.path" "Phase 09B (Blur my Shell)" "${SCHEMAS}"

  EXT_PTR="${BACKUP_DIR}/phase09-glass-ext-latest.path"
  if [[ -f "${EXT_PTR}" ]] && command -v gnome-extensions >/dev/null 2>&1; then
    ORIG_STATE="$(cat "$(cat "${EXT_PTR}")" 2>/dev/null || echo 'disabled')"
    if [[ "${ORIG_STATE}" == "disabled" ]]; then
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] DISABLE EXTENSION: ${EXT_UUID}"
      else
        gnome-extensions disable "${EXT_UUID}" 2>/dev/null || true
        echo "DISABLED: ${EXT_UUID} (restored native transparency)"
      fi
    fi
  fi
fi

echo "Rollback complete."
