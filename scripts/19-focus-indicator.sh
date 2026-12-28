#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A.3 Subtle Active Window Indicator (Tiling Assistant Static Outline)
# Uses BUILT-IN Tiling Assistant focus-hint=3 (STATIC_OUTLINE) — zero extra extensions!
# Default: read-only preview. Explicit --apply or --rollback required. NEVER runs as root/sudo.
#
# Target (Graphite Blue #64A8FF):
#   focus-hint                       = 3                  (STATIC_OUTLINE — persistent thin outline)
#   focus-hint-outline-style         = 1                  (BORDER — outline only, no solid fill!)
#   focus-hint-outline-size          = 2                  (thin 2px border; override with --size 1..4)
#   focus-hint-outline-border-radius = 12                 (matches Libadwaita rounded windows)
#   focus-hint-color                 = 'rgb(100,168,255)' (#64A8FF accent)
# Note: Tiling Assistant automatically hides this outline on maximized & fullscreen windows.
set -euo pipefail

MODE="preview"
SIZE=2
while [[ $# -gt 0 ]]; do
  case "$1" in
    --apply)    MODE="apply"; shift ;;
    --dry-run)  MODE="preview"; shift ;;
    --rollback) MODE="rollback"; shift ;;
    --size)     SIZE="${2:-2}"; shift 2 ;;
    -h|--help)  sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if ! [[ "${SIZE}" =~ ^[1-4]$ ]]; then
  echo "ERROR: --size must be 1, 2, 3, or 4 (got '${SIZE}')." >&2
  exit 1
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

SCHEMA="org.gnome.shell.extensions.tiling-assistant"
REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
PTR="${BACKUP_ROOT}/phase19a3-focus-hint-latest.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="${BACKUP_ROOT}/phase19a3-focus-hint-${STAMP}.tsv"

KEYS=(
  "focus-hint:3"
  "focus-hint-outline-style:1"
  "focus-hint-outline-size:${SIZE}"
  "focus-hint-outline-border-radius:12"
  "focus-hint-color:'rgb(100,168,255)'"
)

# Verify schema & all keys exist
for entry in "${KEYS[@]}"; do
  k="${entry%%:*}"
  if ! gsettings list-keys "${SCHEMA}" 2>/dev/null | grep -qx "${k}"; then
    echo "ERROR: Key '${k}' missing in ${SCHEMA}." >&2
    exit 1
  fi
done

if [[ "${MODE}" == "rollback" ]]; then
  if [[ ! -f "${PTR}" ]]; then
    echo "[INFO] No Phase 19A.3 focus-hint backup pointer found."
    exit 0
  fi
  SF="$(cat "${PTR}")"
  [[ -f "${SF}" ]] || { echo "ERROR: Missing backup file ${SF}" >&2; exit 1; }
  if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside GNOME Wayland session." >&2
    exit 1
  fi
  while IFS=$'\t' read -r sc k mode orig; do
    [[ "${sc}" == \#* || -z "${sc}" ]] && continue
    if [[ "${mode}" == "UNSET" ]]; then
      gsettings reset "${sc}" "${k}"
      echo "[RESET] ${sc}.${k} -> default (${orig})"
    else
      gsettings set "${sc}" "${k}" "${orig}"
      echo "[RESTORED] ${sc}.${k} -> ${orig}"
    fi
  done < "${SF}"
  rm -f "${PTR}"
  echo "Focus indicator rolled back cleanly."
  exit 0
fi

if [[ "${MODE}" == "apply" && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside GNOME Wayland session." >&2
  exit 1
fi

echo "=== Phase 19A.3 Subtle Blue Active Window Outline (#64A8FF) ==="
if [[ "${MODE}" == "preview" ]]; then
  echo "[PREVIEW/DRY-RUN] Zero changes made. Pass --apply to enable."
fi

if [[ "${MODE}" == "apply" && ! -f "${PTR}" ]]; then
  mkdir -p "${BACKUP_ROOT}"
  echo "# HellsKitchen Phase 19A.3 Focus Hint Backup (${STAMP})" > "${BACKUP_FILE}"
  for entry in "${KEYS[@]}"; do
    k="${entry%%:*}"
    path="/$(echo "${SCHEMA}" | tr '.' '/')/${k}"
    orig_dconf="$(dconf read "${path}" 2>/dev/null || true)"
    cur="$(gsettings get "${SCHEMA}" "${k}" 2>/dev/null || echo '')"
    if [[ -z "${orig_dconf}" ]]; then
      printf '%s\t%s\tUNSET\t%s\n' "${SCHEMA}" "${k}" "${cur}" >> "${BACKUP_FILE}"
    else
      printf '%s\t%s\tEXPLICIT\t%s\n' "${SCHEMA}" "${k}" "${orig_dconf}" >> "${BACKUP_FILE}"
    fi
  done
  echo "${BACKUP_FILE}" > "${PTR}"
  echo "Saved backup: ${BACKUP_FILE}"
fi

for entry in "${KEYS[@]}"; do
  k="${entry%%:*}"
  val="${entry#*:}"
  cur="$(gsettings get "${SCHEMA}" "${k}" 2>/dev/null || echo '')"
  if [[ "${cur}" == "${val}" ]]; then
    echo "[OK] Already set: ${k} = ${val}"
  elif [[ "${MODE}" == "preview" ]]; then
    echo "[DRY-RUN] ${SCHEMA}.${k}: ${cur} -> ${val}"
  else
    gsettings set "${SCHEMA}" "${k}" "${val}"
    echo "[APPLIED] ${SCHEMA}.${k}: ${cur} -> ${val}"
  fi
done

echo ""
echo "Note: Hidden automatically on maximized & fullscreen windows."
echo "Rollback anytime with: /home/mahdi/Ubuntu-Setup/scripts/19-focus-indicator.sh --rollback"
