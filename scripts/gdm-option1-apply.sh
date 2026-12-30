#!/usr/bin/env bash
# HellsKitchen OS 2.0 — Safe GDM3 Option 1 (Official dconf Greeter Defaults)
# Does NOT modify gdm.css, gdm-theme.gresource, or /etc/gdm3/greeter.dconf-defaults!
#
# Applies via official Ubuntu 26.04 drop-in /usr/share/gdm/dconf/95-hellskitchen-gdm
# and compiles using /usr/share/gdm/generate-config:
#   - Dark color scheme & Soft Blue accent
#   - Inter 11 typography, 12h clock + weekday + battery %
#   - We10XOS-cursors (24px, Windows-style white arrow/blue ring/I-beam) copied world-readably to /usr/share/icons/ (fallback: WhiteSur-cursors -> Bibata-Modern-Ice)
#   - Papirus-Dark / WhiteSur-dark system icon theme
#   - Obsidian Glass 4K wallpaper copied world-readably to /usr/share/backgrounds/hellskitchen/
#
# Note: Stock Ubuntu 26.04 gdm.css sets #lockDialogGroup { background-color: #222226; },
# so the wallpaper behind the login box requires Option 2 (custom gdm-theme.gresource).
#
# Usage:
#   ./scripts/gdm-option1-apply.sh --dry-run   # default preview (no sudo needed)
#   sudo ./scripts/gdm-option1-apply.sh --apply
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
WP_SRC="${REPO_ROOT}/wallpapers/hellskitchen-obsidian-glass-4k.png"
WP_DST_DIR="/usr/share/backgrounds/hellskitchen"
WP_DST="${WP_DST_DIR}/hellskitchen-obsidian-glass-4k.png"
DROPIN="/usr/share/gdm/dconf/95-hellskitchen-gdm"
BACKUP_DIR="/var/backups/hellskitchen-gdm"

TARGET_USER="${SUDO_USER:-${USER}}"
TARGET_HOME="$(getent passwd "${TARGET_USER}" 2>/dev/null | cut -d: -f6 || echo "${HOME}")"
DO_APPLY=0
for arg in "$@"; do
  case "${arg}" in
    --apply) DO_APPLY=1 ;;
    --dry-run) DO_APPLY=0 ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    *) echo "ERROR: Unknown option '${arg}'" >&2; exit 1 ;;
  esac
done

# Pick cursor theme available to gdm user (prefer Windows-style We10XOS-cursors)
CURSOR_THEME="Bibata-Modern-Ice"
CURSOR_SRC=""
CURSOR_DST=""
CURSOR_MARKER=""
COPY_CURSOR=0
for cand in We10XOS-cursors WhiteSur-cursors; do
  if [[ -d "/usr/share/icons/${cand}/cursors" ]]; then
    CURSOR_THEME="${cand}"
    CURSOR_DST="/usr/share/icons/${cand}"
    CURSOR_MARKER="${CURSOR_DST}/.hellskitchen-v2-installed"
    break
  elif [[ -d "${TARGET_HOME}/.local/share/icons/${cand}/cursors" ]]; then
    CURSOR_THEME="${cand}"
    CURSOR_SRC="${TARGET_HOME}/.local/share/icons/${cand}"
    CURSOR_DST="/usr/share/icons/${cand}"
    CURSOR_MARKER="${CURSOR_DST}/.hellskitchen-v2-installed"
    COPY_CURSOR=1
    break
  fi
done

ICON_THEME="Papirus-Dark"
[[ -f "/usr/share/icons/WhiteSur-dark/index.theme" ]] && ICON_THEME="WhiteSur-dark"

DROPIN_CONTENT="$(cat <<EOF
# HellsKitchen OS 2.0 — Safe GDM3 Greeter Defaults (Option 1, zero CSS overrides)
# Remove this file and run /usr/share/gdm/generate-config to revert.

[org/gnome/desktop/interface]
color-scheme='prefer-dark'
accent-color='blue'
font-name='Inter 11'
document-font-name='Inter 11'
monospace-font-name='JetBrains Mono 11'
cursor-theme='${CURSOR_THEME}'
cursor-size=24
icon-theme='${ICON_THEME}'
clock-format='12h'
clock-show-weekday=true
show-battery-percentage=true

[org/gnome/desktop/background]
picture-uri='file://${WP_DST}'
picture-uri-dark='file://${WP_DST}'
picture-options='zoom'
primary-color='#111113'

[org/gnome/desktop/screensaver]
picture-uri='file://${WP_DST}'
picture-options='zoom'
primary-color='#111113'
EOF
)"

echo "=== HellsKitchen OS 2.0 — Safe GDM3 Option 1 ==="
echo "Mode          : $([[ "${DO_APPLY}" -eq 1 ]] && echo 'APPLY' || echo 'DRY-RUN (no changes written)')"
echo "Drop-in file  : ${DROPIN}"
echo "Cursor theme  : ${CURSOR_THEME} $([[ "${COPY_CURSOR}" -eq 1 ]] && echo "(will copy from ${CURSOR_SRC})" || echo '(already in /usr/share/icons)')"
echo "Icon theme    : ${ICON_THEME}"
echo "Wallpaper     : ${WP_DST}"
echo ""
echo "--- Planned drop-in content ---"
echo "${DROPIN_CONTENT}"
echo "-------------------------------"

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo ""
  echo "[DRY-RUN] Would:"
  echo "  1. Back up /etc/gdm3/greeter.dconf-defaults -> ${BACKUP_DIR}/"
  [[ -f "${WP_SRC}" ]] && echo "  2. Copy ${WP_SRC} -> ${WP_DST} (0644)"
  [[ "${COPY_CURSOR}" -eq 1 ]] && echo "  3. Copy ${CURSOR_SRC} -> ${CURSOR_DST} (0755/0644)"
  echo "  4. Write ${DROPIN} (0644)"
  echo "  5. Compile via /usr/share/gdm/generate-config"
  echo ""
  echo "To apply: sudo ${SCRIPT_DIR}/gdm-option1-apply.sh --apply"
  exit 0
fi

if [[ "${EUID}" -ne 0 ]]; then
  echo "ERROR: --apply requires root privileges. Run with: sudo $0 --apply" >&2
  exit 1
fi

if [[ ! -x /usr/share/gdm/generate-config ]]; then
  echo "ERROR: /usr/share/gdm/generate-config missing (unexpected Ubuntu/GDM3 layout)." >&2
  exit 1
fi

# 1. Backup existing greeter config once
mkdir -p "${BACKUP_DIR}"
if [[ -f /etc/gdm3/greeter.dconf-defaults && ! -f "${BACKUP_DIR}/greeter.dconf-defaults.orig" ]]; then
  cp -a /etc/gdm3/greeter.dconf-defaults "${BACKUP_DIR}/greeter.dconf-defaults.orig"
  echo "[OK] Backed up /etc/gdm3/greeter.dconf-defaults"
fi

# 2. World-readable wallpaper
if [[ -f "${WP_SRC}" ]]; then
  install -d -m 0755 "${WP_DST_DIR}"
  install -m 0644 "${WP_SRC}" "${WP_DST}"
  echo "[OK] Installed wallpaper: ${WP_DST}"
fi

# 3. World-readable cursor theme (if needed)
if [[ "${COPY_CURSOR}" -eq 1 ]]; then
  rm -rf "${CURSOR_DST}"
  cp -a "${CURSOR_SRC}" "${CURSOR_DST}"
  chown -R root:root "${CURSOR_DST}"
  find "${CURSOR_DST}" -type d -exec chmod 0755 {} +
  find "${CURSOR_DST}" -type f -exec chmod 0644 {} +
  touch "${CURSOR_MARKER}"
  echo "[OK] Installed cursor theme for GDM3: ${CURSOR_DST}"
fi

# 4. Write official GDM3 dconf drop-in (leaves Ubuntu's 00-upstream-settings & 90-debian-settings untouched)
printf '%s\n' "${DROPIN_CONTENT}" > "${DROPIN}"
chmod 0644 "${DROPIN}"
echo "[OK] Wrote ${DROPIN}"

# 5. Compile via Ubuntu 26.04 official generator
/usr/share/gdm/generate-config
echo "[OK] Compiled /var/lib/gdm3/greeter-dconf-defaults via /usr/share/gdm/generate-config"
echo ""
echo "[DONE] GDM3 Option 1 applied! Lock/reboot or switch to login screen to see changes."
echo "Note : Stock Ubuntu gdm.css keeps #lockDialogGroup solid #222226; font, cursor, clock, dark mode & blue accent now match HellsKitchen."
echo "Undo : sudo ${SCRIPT_DIR}/gdm-option1-rollback.sh"
