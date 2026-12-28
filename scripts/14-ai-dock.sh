#!/usr/bin/env bash
# HellsKitchen OS — Phase 14: AI Dock Organization
# Proposed order:
#   1. Files  2. Brave  3. ChatGPT  4. Gemini  5. Antigravity App
#   6. Antigravity IDE  7. Ptyxis Terminal  8. Settings
# Preserves Firefox (does NOT uninstall), existing dock look, 42px icons, blur, monitors, wallpaper.
# Refuses to modify favorite-apps until ALL 8 matching .desktop IDs are installed.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside your active GNOME Wayland session." >&2
  exit 1
fi

SEARCH_DIRS=(
  "${HOME}/.local/share/applications"
  "/usr/share/applications"
  "/var/lib/snapd/desktop/applications"
)

find_desktop_id() {
  shift 0
  for id in "$@"; do
    for dir in "${SEARCH_DIRS[@]}"; do
      if [[ -f "${dir}/${id}" ]]; then
        echo "${id}"
        return 0
      fi
    done
  done
  return 1
}

FOUND=()
MISSING=()

resolve_slot() {
  local label="$1"; shift
  local id
  if id="$(find_desktop_id "$@")"; then
    echo "[FOUND]   ${label} -> ${id}"
    FOUND+=("'${id}'")
  else
    echo "[MISSING] ${label} (searched: $*)"
    MISSING+=("${label}")
  fi
}

echo "=== Detecting Installed Desktop IDs ==="
resolve_slot "1. Files"            "org.gnome.Nautilus.desktop"
resolve_slot "2. Brave"            "brave-browser.desktop" "com.brave.Browser.desktop"
resolve_slot "3. ChatGPT"          "chatgpt.desktop" "com.openai.ChatGPT.desktop" "openai-chatgpt.desktop"
resolve_slot "4. Gemini"           "hellskitchen-gemini.desktop"
resolve_slot "5. Antigravity App"  "antigravity-app.desktop"
resolve_slot "6. Antigravity IDE"  "antigravity-ide.desktop" "antigravity.desktop"
resolve_slot "7. Ptyxis Terminal"  "org.gnome.Ptyxis.desktop"
resolve_slot "8. Settings"         "org.gnome.Settings.desktop"

echo ""
if [[ "${#MISSING[@]}" -gt 0 ]]; then
  echo "INFO: Dock favorites NOT modified because ${#MISSING[@]} app(s) are not installed yet:"
  printf '  - %s\n' "${MISSING[@]}"
  echo "Install missing apps first, then re-run: $0"
  exit 0
fi

FAVS="["
for i in "${!FOUND[@]}"; do
  [[ "${i}" -gt 0 ]] && FAVS+=", "
  FAVS+="${FOUND[${i}]}"
done
FAVS+="]"

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase14-dock-latest.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="${BACKUP_DIR}/phase14-dock-${STAMP}.orig"

CUR="$(gsettings get org.gnome.shell favorite-apps)"
if [[ "${CUR}" == "${FAVS}" ]]; then
  echo "OK (already configured): favorite-apps matches proposed order."
  exit 0
fi

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Backup favorite-apps -> ${BACKUP_FILE}"
  echo "[DRY-RUN] SET favorite-apps -> ${FAVS}"
  exit 0
fi

if [[ ! -f "${LATEST_PTR}" ]]; then
  mkdir -p "${BACKUP_DIR}"
  printf '%s\n' "${CUR}" > "${BACKUP_FILE}"
  echo "${BACKUP_FILE}" > "${LATEST_PTR}"
  echo "Backed up previous favorites: ${BACKUP_FILE}"
fi

gsettings set org.gnome.shell favorite-apps "${FAVS}"
echo "APPLIED: favorite-apps -> ${FAVS}"
echo "Preserved: Firefox, floating dock, 42px icons, intellihide, blue-grey glass, dual monitors, wallpaper."
