#!/usr/bin/env bash
# HellsKitchen OS 2.0 — Verified Pre-Migration Backup (Read-Only Against Live System)
# Captures complete user desktop state, extensions, themes, GTK/Qt configs, hk-desktop-v1,
# monitors, systemd user units, keybindings, dock favorites, wallpaper, and journal baseline.
# Generates SHA256SUMS for every captured file. Never modifies live settings or requires root.
#
# Usage: ./v2/scripts/backup.sh [backup_root]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
BACKUP_ROOT="${1:-${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT_DIR="${BACKUP_ROOT}/v2-pre-migration-${STAMP}"

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run backup.sh as root/sudo." >&2
  exit 1
fi

mkdir -p "${OUT_DIR}/files" "${OUT_DIR}/dconf" "${OUT_DIR}/meta"
chmod 700 "${OUT_DIR}"

echo "=== HellsKitchen OS 2.0 Pre-Migration Backup ==="
echo "Destination: ${OUT_DIR}"

# 1. Full dconf dump + targeted dumps for fast scoped recovery
if command -v dconf >/dev/null 2>&1; then
  dconf dump / > "${OUT_DIR}/dconf/full.ini" 2>/dev/null || true
  for path in \
    /org/gnome/desktop/interface/ \
    /org/gnome/desktop/wm/preferences/ \
    /org/gnome/desktop/background/ \
    /org/gnome/desktop/screensaver/ \
    /org/gnome/desktop/input-sources/ \
    /org/gnome/desktop/peripherals/touchpad/ \
    /org/gnome/settings-daemon/plugins/media-keys/ \
    /org/gnome/mutter/ \
    /org/gnome/shell/ \
    /org/gnome/shell/extensions/user-theme/ \
    /org/gnome/shell/extensions/dash-to-dock/ \
    /org/gnome/shell/extensions/blur-my-shell/ \
    /org/gnome/shell/extensions/tilingshell/ \
    /org/gnome/shell/extensions/clipboard-history/; do
    fname="$(echo "${path}" | tr '/' '_' | sed 's/^_//;s/_$//').ini"
    dconf dump "${path}" > "${OUT_DIR}/dconf/${fname}" 2>/dev/null || true
  done
  echo "[OK] dconf dumps captured"
else
  echo "[WARN] dconf binary not available"
fi

# 2. Live GNOME metadata, extensions, keybindings, favorites, wallpaper, monitors
{
  echo "DATE=$(date -Is)"
  echo "USER=${USER}"
  echo "HOME=${HOME}"
  echo "KERNEL=$(uname -r)"
  echo "GNOME_SHELL=$(gnome-shell --version 2>/dev/null || echo unknown)"
  echo "SESSION_TYPE=${XDG_SESSION_TYPE:-unknown}"
  echo "CURRENT_DESKTOP=${XDG_CURRENT_DESKTOP:-unknown}"
  echo "MGLRU=$(cat /sys/kernel/mm/lru_gen/enabled 2>/dev/null || echo unknown)"
  echo "IWLMVM_POWER_SCHEME=$(cat /sys/module/iwlmvm/parameters/power_scheme 2>/dev/null || echo unknown)"
  echo "POWER_PROFILE=$(powerprofilesctl get 2>/dev/null || echo unknown)"
  echo "REPO_BRANCH=$(git -C "${REPO_ROOT}" branch --show-current 2>/dev/null || echo unknown)"
  echo "REPO_COMMIT=$(git -C "${REPO_ROOT}" rev-parse HEAD 2>/dev/null || echo unknown)"
} > "${OUT_DIR}/meta/system-info.txt"

gnome-extensions list --enabled > "${OUT_DIR}/meta/extensions-enabled.txt" 2>/dev/null || true
gnome-extensions list > "${OUT_DIR}/meta/extensions-all.txt" 2>/dev/null || true
gsettings get org.gnome.shell favorite-apps > "${OUT_DIR}/meta/favorite-apps.txt" 2>/dev/null || true
gsettings get org.gnome.desktop.background picture-uri > "${OUT_DIR}/meta/wallpaper-light.txt" 2>/dev/null || true
gsettings get org.gnome.desktop.background picture-uri-dark > "${OUT_DIR}/meta/wallpaper-dark.txt" 2>/dev/null || true
gsettings get org.gnome.desktop.interface color-scheme > "${OUT_DIR}/meta/color-scheme.txt" 2>/dev/null || true
gsettings get org.gnome.desktop.interface gtk-theme > "${OUT_DIR}/meta/gtk-theme.txt" 2>/dev/null || true
gsettings get org.gnome.desktop.interface icon-theme > "${OUT_DIR}/meta/icon-theme.txt" 2>/dev/null || true
gsettings get org.gnome.desktop.interface cursor-theme > "${OUT_DIR}/meta/cursor-theme.txt" 2>/dev/null || true
gsettings get org.gnome.desktop.wm.preferences button-layout > "${OUT_DIR}/meta/button-layout.txt" 2>/dev/null || true

# 3. Baseline performance & journal errors (for post-migration diff)
{
  echo "# Phase A Pre-Migration Snapshot ($(date -Is))"
  echo "--- free -m ---"
  free -m 2>/dev/null || true
  echo "--- swapon --show ---"
  swapon --show 2>/dev/null || true
  echo "--- gnome-shell ps ---"
  ps -C gnome-shell -o pid,rss,vsz,pcpu,pmem,etime 2>/dev/null || true
  echo "--- thermals ---"
  for z in /sys/class/thermal/thermal_zone*; do
    [[ -r "${z}/type" && -r "${z}/temp" ]] && echo "$(cat "${z}/type"): $(cat "${z}/temp")"
  done
  echo "--- battery ---"
  upower -i /org/freedesktop/UPower/devices/battery_BAT0 2>/dev/null | grep -E 'state|percentage|energy-rate|energy-full:|capacity:' || true
  echo "--- failed units ---"
  systemctl --failed --no-pager 2>/dev/null || true
  systemctl --user --failed --no-pager 2>/dev/null || true
} > "${OUT_DIR}/meta/baseline-metrics.txt"

journalctl --user -b -p err..emerg --no-pager > "${OUT_DIR}/meta/journal-user-errors-baseline.txt" 2>/dev/null || true
journalctl --user -b /usr/bin/gnome-shell --no-pager > "${OUT_DIR}/meta/journal-gnome-shell-baseline.txt" 2>/dev/null || true

# 4. Copy user files (relative paths under files/home/...) — skip huge caches & unrelated data
copy_rel() {
  local rel="$1"
  local src="${HOME}/${rel}"
  if [[ -e "${src}" || -L "${src}" ]]; then
    local dst="${OUT_DIR}/files/home/${rel}"
    mkdir -p "$(dirname "${dst}")"
    cp -a "${src}" "${dst}"
    echo "[OK] ${rel}"
  else
    echo "[SKIP] ${rel} (not present)"
  fi
}

# Desktop & theme files
copy_rel ".config/monitors.xml"
copy_rel ".config/background"
copy_rel ".config/gtk-3.0"
copy_rel ".config/gtk-4.0"
copy_rel ".config/qt5ct"
copy_rel ".config/qt6ct"
copy_rel ".config/Kvantum"
copy_rel ".config/environment.d"
copy_rel ".config/autostart"
copy_rel ".config/systemd/user"
copy_rel ".config/starship.toml"
copy_rel ".zshrc"
copy_rel ".themes"
copy_rel ".local/share/themes"
copy_rel ".local/share/hk-desktop-v1"
copy_rel ".local/share/gnome-shell/extensions"
copy_rel ".local/share/applications"

# Copy only small custom scripts in ~/.local/bin (skip large binaries like 80MB obscura!)
if [[ -d "${HOME}/.local/bin" ]]; then
  mkdir -p "${OUT_DIR}/files/home/.local/bin"
  while IFS= read -r -d '' f; do
    sz="$(stat -c%s "${f}" 2>/dev/null || echo 0)"
    if [[ "${sz}" -lt 5242880 ]]; then
      cp -a "${f}" "${OUT_DIR}/files/home/.local/bin/"
    else
      echo "$(basename "${f}") (${sz} bytes) — skipped binary" >> "${OUT_DIR}/meta/skipped-large-bins.txt"
    fi
  done < <(find "${HOME}/.local/bin" -maxdepth 1 -type f -print0)
  echo "[OK] .local/bin (scripts/small files; large binaries indexed)"
fi

# 5. Record SHA-256 checksums for every file inside OUT_DIR
(
  cd "${OUT_DIR}"
  find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
  sha256sum -c SHA256SUMS --quiet
)

FILE_COUNT="$(wc -l < "${OUT_DIR}/SHA256SUMS")"
echo "${OUT_DIR}" > "${BACKUP_ROOT}/v2-pre-migration-latest.path"
echo "[PASS] Backup verified: ${FILE_COUNT} files checksummed OK"
echo "Latest pointer: ${BACKUP_ROOT}/v2-pre-migration-latest.path"
