#!/usr/bin/env bash
# HellsKitchen OS — Phase 21: WhiteSur Icons & Cursors (Option A — User-Level Only)
# Approved choices:
#   - Option A: Icons + Cursor ONLY (ZERO GTK3/GTK4/Libadwaita theme overrides!)
#   - Icon theme:   WhiteSur-dark    (~/.local/share/icons/WhiteSur-dark)
#   - Cursor theme: WhiteSur-cursors (~/.local/share/icons/WhiteSur-cursors, 24px)
#   - Preserves: right-side native :minimize,maximize,close, 42px Dock, PWA icons, scaling, security.
#
# Official upstream repos (MIT/GPL open source, NO proprietary Apple assets):
#   - https://github.com/vinceliuice/WhiteSur-icon-theme
#   - https://github.com/vinceliuice/WhiteSur-cursors
#
# Default: read-only preview. Explicit --apply required. NEVER runs as root/sudo.
# Usage: ./scripts/21-whitesur-icons-apply.sh [--dry-run | --apply]
set -euo pipefail

DO_APPLY=0
for arg in "$@"; do
  case "${arg}" in
    --apply)   DO_APPLY=1 ;;
    --dry-run) DO_APPLY=0 ;;
    -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

for cmd in git gsettings dconf; do
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    echo "ERROR: Required command missing: ${cmd}" >&2
    exit 1
  fi
done

ICON_ROOT="${HOME}/.local/share/icons"
ICON_THEME_NAME="WhiteSur-dark"
CURSOR_THEME_NAME="WhiteSur-cursors"
CURSOR_SIZE="24"

REPO_ICONS="https://github.com/vinceliuice/WhiteSur-icon-theme.git"
REPO_CURSORS="https://github.com/vinceliuice/WhiteSur-cursors.git"

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-/home/mahdi/Ubuntu-Setup/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="${BACKUP_ROOT}/phase21-whitesur-${STAMP}.tsv"
PTR="${BACKUP_ROOT}/phase21-whitesur-latest.path"

echo "=== HellsKitchen OS Phase 21 — WhiteSur Icons & Cursors (Option A) ==="
echo "Mode          : $([[ "${DO_APPLY}" -eq 1 ]] && echo 'APPLY' || echo 'DRY-RUN (read-only preview)')"
echo "Install root  : ${ICON_ROOT} (user-level, ZERO sudo!)"
echo "Icon theme    : ${ICON_THEME_NAME}"
echo "Cursor theme  : ${CURSOR_THEME_NAME} (${CURSOR_SIZE}px)"
echo "Preserved     : native GTK/Libadwaita, right-side :minimize,maximize,close, 42px Dock, PWA SVGs, scaling"
echo ""

CUR_ICON="$(gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null || echo '')"
CUR_CURSOR="$(gsettings get org.gnome.desktop.interface cursor-theme 2>/dev/null || echo '')"
CUR_CSIZE="$(gsettings get org.gnome.desktop.interface cursor-size 2>/dev/null || echo '')"
echo "Current icon-theme   : ${CUR_ICON} -> '${ICON_THEME_NAME}'"
echo "Current cursor-theme : ${CUR_CURSOR} -> '${CURSOR_THEME_NAME}'"
echo "Current cursor-size  : ${CUR_CSIZE} -> ${CURSOR_SIZE}"

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo ""
  echo "[DRY-RUN] Would:"
  echo "  1. Shallow-clone official WhiteSur-icon-theme & WhiteSur-cursors into temp dir"
  echo "  2. Install strictly to ${ICON_ROOT} (no /usr/share/icons changes, no sudo)"
  echo "  3. Verify index.theme & cursors/ directories before switching GSettings"
  echo "  4. Back up current icon-theme, cursor-theme, cursor-size -> ${BACKUP_FILE}"
  echo "  5. Apply WhiteSur-dark & WhiteSur-cursors (24px) via GSettings"
  echo "  6. Refresh user icon cache"
  echo "Re-run with --apply on your live host terminal."
  exit 0
fi

if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside your active GNOME Wayland session." >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT
mkdir -p "${ICON_ROOT}"

# 1. Install WhiteSur icon theme (user-level only, skip if already present)
if [[ -f "${ICON_ROOT}/${ICON_THEME_NAME}/index.theme" ]]; then
  echo "[OK] Already installed: ${ICON_ROOT}/${ICON_THEME_NAME}"
else
  echo ""
  echo "=== Cloning & Installing WhiteSur-icon-theme (user-level) ==="
  git clone --depth 1 "${REPO_ICONS}" "${TMP_DIR}/WhiteSur-icon-theme"
  (cd "${TMP_DIR}/WhiteSur-icon-theme" && ./install.sh -d "${ICON_ROOT}" -t default)
fi

if [[ ! -f "${ICON_ROOT}/${ICON_THEME_NAME}/index.theme" ]]; then
  echo "ERROR: ${ICON_ROOT}/${ICON_THEME_NAME}/index.theme missing after install — aborting safely!" >&2
  exit 1
fi
echo "[PASS] Verified icon theme: ${ICON_ROOT}/${ICON_THEME_NAME}"

# 2. Install WhiteSur cursors (user-level only, skip if already present)
if [[ -f "${ICON_ROOT}/${CURSOR_THEME_NAME}/index.theme" && -d "${ICON_ROOT}/${CURSOR_THEME_NAME}/cursors" ]]; then
  echo "[OK] Already installed: ${ICON_ROOT}/${CURSOR_THEME_NAME}"
else
  echo ""
  echo "=== Cloning & Installing WhiteSur-cursors (user-level) ==="
  git clone --depth 1 "${REPO_CURSORS}" "${TMP_DIR}/WhiteSur-cursors"
  cp -a "${TMP_DIR}/WhiteSur-cursors/dist" "${ICON_ROOT}/${CURSOR_THEME_NAME}"
fi

if [[ ! -f "${ICON_ROOT}/${CURSOR_THEME_NAME}/index.theme" || ! -d "${ICON_ROOT}/${CURSOR_THEME_NAME}/cursors" ]]; then
  echo "ERROR: ${ICON_ROOT}/${CURSOR_THEME_NAME} incomplete after install — aborting safely!" >&2
  exit 1
fi
echo "[PASS] Verified cursor theme: ${ICON_ROOT}/${CURSOR_THEME_NAME}"

# 3. Save exact pre-change state once (for 1-command rollback)
if [[ ! -f "${PTR}" ]]; then
  mkdir -p "${BACKUP_ROOT}"
  echo "# HellsKitchen OS Phase 21 Pre-Change Backup (${STAMP})" > "${BACKUP_FILE}"
  for k in icon-theme cursor-theme cursor-size; do
    dc="$(dconf read "/org/gnome/desktop/interface/${k}" 2>/dev/null || true)"
    cur="$(gsettings get org.gnome.desktop.interface "${k}")"
    if [[ -z "${dc}" ]]; then
      printf 'org.gnome.desktop.interface\t%s\tUNSET\t%s\n' "${k}" "${cur}" >> "${BACKUP_FILE}"
    else
      printf 'org.gnome.desktop.interface\t%s\tEXPLICIT\t%s\n' "${k}" "${dc}" >> "${BACKUP_FILE}"
    fi
  done
  echo "${BACKUP_FILE}" > "${PTR}"
  echo "Saved rollback backup: ${BACKUP_FILE}"
fi

# 4. Apply strictly the 3 requested interface keys (ZERO GTK/Shell/button-layout/Dock changes!)
gsettings set org.gnome.desktop.interface icon-theme "${ICON_THEME_NAME}"
gsettings set org.gnome.desktop.interface cursor-theme "${CURSOR_THEME_NAME}"
gsettings set org.gnome.desktop.interface cursor-size "${CURSOR_SIZE}"

# 5. Refresh icon cache if tool exists
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t "${ICON_ROOT}/${ICON_THEME_NAME}" >/dev/null 2>&1 || true
fi

echo ""
echo "[APPLIED] WhiteSur-dark icons & WhiteSur-cursors (24px) active!"
echo "Untouched: GTK3/GTK4/Libadwaita theme, right-side :minimize,maximize,close, 42px Dock, PWA icons, scaling."
echo "Note: Log out/in once (or reopen apps) if any running window keeps the old cursor."
echo "Next: /home/mahdi/Ubuntu-Setup/scripts/21-whitesur-icons-verify.sh"
echo "Undo: /home/mahdi/Ubuntu-Setup/scripts/21-whitesur-icons-rollback.sh"
