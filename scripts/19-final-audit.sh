#!/usr/bin/env bash
# HellsKitchen OS — Phase 19E Read-Only Final System Review & Cleanup Audit
# Zero sudo. Zero installs. Zero removals. Zero file deletions. Zero credential access.
# Saves redacted report under /home/mahdi/Ubuntu-Setup/logs/.
set -uo pipefail

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
LOG_DIR="${REPO_ROOT}/logs"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase19e-final-audit-${STAMP}.txt"
mkdir -p "${LOG_DIR}"

{
  echo "============================================================"
  echo "HellsKitchen OS — Phase 19E Final System Audit (${STAMP})"
  echo "============================================================"
  echo "SESSION_TYPE : ${XDG_SESSION_TYPE:-unset}"
  echo "DBUS_SESSION : $([[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && echo 'present' || echo 'UNSET (live session checks partial)')"

  echo ""
  echo "=== 1. Software & Package Audit (Read-Only) ==="
  echo "  Manually installed APT packages: $(apt-mark showmanual 2>/dev/null | wc -l)"
  echo "  Total installed dpkg packages  : $(dpkg-query -W 2>/dev/null | wc -l)"
  echo "--- APT autoremove simulation (DO NOT RUN REAL AUTOREMOVE) ---"
  apt-get -s autoremove 2>/dev/null | grep -E "^Remv |upgraded,|newly installed" || echo "  (none)"
  echo "--- Reverse dependencies of previously flagged packages ---"
  for p in libflashrom1 libftdi1-2 libjcat1; do
    echo "  ${p} ($(dpkg-query -W -f='${Version}' "${p}" 2>/dev/null || echo 'absent')):"
    apt-cache rdepends --installed "${p}" 2>/dev/null | tail -n +3 | sed 's/^/    /' || true
  done
  echo "--- Snap packages (including disabled revisions) ---"
  if command -v snap >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    snap list --all 2>/dev/null || echo "  (snap list unavailable)"
  else
    echo "  Snap files in /var/lib/snapd/snaps: $(ls -1 /var/lib/snapd/snaps/*.snap 2>/dev/null | wc -l)"
  fi
  echo "--- Third-party APT sources ---"
  ls -1 /etc/apt/sources.list.d/ 2>/dev/null | sed 's/^/  /'

  echo ""
  echo "=== 2. Antigravity Old Installation Reference Audit ==="
  OLD_IDE="${HOME}/.local/opt/antigravity-ide"
  if [[ -d "${OLD_IDE}" ]]; then
    echo "  Old copy PRESENT: ${OLD_IDE} (size: $(du -sh "${OLD_IDE}" 2>/dev/null | awk '{print $1}'))"
    echo "  Running processes referencing old path: $(pgrep -af "local/opt/antigravity-ide" 2>/dev/null | wc -l)"
    echo "  Desktop launchers referencing old path:"
    grep -rl "local/opt/antigravity-ide" "${HOME}/.local/share/applications" /usr/share/applications 2>/dev/null | sed 's/^/    /' || echo "    none"
    echo "  PATH includes old dir?: $(echo ":${PATH}:" | grep -q "local/opt/antigravity-ide" && echo 'YES' || echo 'no')"
    echo "  Symlinks into old dir under ~/.local/bin:"
    find "${HOME}/.local/bin" -lname "*antigravity-ide*" 2>/dev/null | sed 's/^/    /' || echo "    none"
  else
    echo "  Old copy ABSENT: ${OLD_IDE}"
  fi
  echo "  New protected IDE: $([[ -x /opt/antigravity-ide/antigravity-ide ]] && stat -c '%U:%G:%a %n' /opt/antigravity-ide/antigravity-ide || echo 'not visible')"
  echo "  Working App      : $([[ -x /opt/Antigravity/antigravity-app ]] && stat -c '%U:%G:%a %n' /opt/Antigravity/antigravity-app || echo 'not visible')"

  echo ""
  echo "=== 3. Storage & Cache Audit (Read-Only, Zero Personal Contents) ==="
  df -h / 2>/dev/null | sed 's/^/  /'
  for p in /var/cache/apt/archives /var/log/journal /var/lib/snapd/snaps \
           "${HOME}/.cache" "${REPO_ROOT}/backups" "${REPO_ROOT}/logs"; do
    [[ -e "${p}" ]] && printf "  %-38s : %s\n" "${p}" "$(du -sh "${p}" 2>/dev/null | awk '{print $1}')"
  done
  echo "  Known installer archives in ~/Downloads (names/sizes only):"
  ls -lh "${HOME}/Downloads"/*.deb "${HOME}/Downloads"/*.tar.* "${HOME}/Downloads"/*.AppImage 2>/dev/null | awk '{print "    " $5 "  " $9}' || echo "    (none visible)"

  echo ""
  echo "=== 4. Stability, Performance & Services ==="
  if command -v systemctl >/dev/null 2>&1; then
    echo "  Failed system units: $(systemctl --failed --no-legend 2>/dev/null | wc -l)"
    echo "  Failed user units  : $(systemctl --user --failed --no-legend 2>/dev/null | wc -l)"
    echo "  fstrim.timer       : $(systemctl is-enabled fstrim.timer 2>/dev/null || echo 'N/A')"
  fi
  command -v systemd-analyze >/dev/null 2>&1 && echo "  Boot time          : $(systemd-analyze 2>/dev/null | head -n1 || echo 'N/A')"
  command -v powerprofilesctl >/dev/null 2>&1 && echo "  Power profile      : $(powerprofilesctl get 2>/dev/null || echo 'N/A')"
  free -h | sed 's/^/  /'
  echo "  PSI memory: $(head -n1 /proc/pressure/memory 2>/dev/null || echo 'N/A')"
  echo "  PSI io    : $(head -n1 /proc/pressure/io 2>/dev/null || echo 'N/A')"
  echo "  DRI render: $(ls -l /dev/dri/renderD* 2>/dev/null || echo 'N/A')"
  if command -v journalctl >/dev/null 2>&1; then
    echo "  Recent GNOME errors (current boot, counts):"
    JLOG="$(journalctl --user -b --no-pager -p warning..emerg 2>/dev/null || true)"
    printf "    needs an allocation    : %s\n" "$(printf '%s\n' "${JLOG}" | grep -ci 'needs an allocation' || true)"
    printf "    size change accounting : %s\n" "$(printf '%s\n' "${JLOG}" | grep -ci 'size change accounting' || true)"
    printf "    scale-x/y inf          : %s\n" "$(printf '%s\n' "${JLOG}" | grep -ciE 'scale-[xy].*inf' || true)"
  fi
  echo "  Autostart entries (~/.config/autostart):"
  ls -1 "${HOME}/.config/autostart" 2>/dev/null | sed 's/^/    /' || echo "    (none)"

  echo ""
  echo "=== 5. Security Status (Read-Only) ==="
  echo "  gather_data_sampling : $(cat /sys/devices/system/cpu/vulnerabilities/gather_data_sampling 2>/dev/null || echo 'N/A')"
  echo "  mmio_stale_data      : $(cat /sys/devices/system/cpu/vulnerabilities/mmio_stale_data 2>/dev/null || echo 'N/A')"
  echo "  intel-microcode      : $(dpkg-query -W -f='${Version}' intel-microcode 2>/dev/null || echo 'N/A')"
  echo "  AppArmor profiles    : $(ls -1 /etc/apparmor.d/*antigravity* 2>/dev/null | tr '\n' ' ')"
  echo "  userns restriction   : $(sysctl -n kernel.apparmor_restrict_unprivileged_userns 2>/dev/null || echo 'N/A')"
  echo "  UFW config ENABLED   : $(grep '^ENABLED=' /etc/ufw/ufw.conf 2>/dev/null || echo 'requires sudo / unreadable')"
  echo "  (Check live UFW with 'sudo ufw status verbose' separately — zero sudo used here.)"

  echo ""
  echo "=== 6. UX & Configuration Snapshot ==="
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "  button-layout        : $(gsettings get org.gnome.desktop.wm.preferences button-layout)"
    echo "  center-new-windows   : $(gsettings get org.gnome.mutter center-new-windows)"
    echo "  dock click-action    : $(gsettings get org.gnome.shell.extensions.dash-to-dock click-action)"
    echo "  tiling focus-hint    : $(gsettings get org.gnome.shell.extensions.tiling-assistant focus-hint)"
    echo "  tiling all-ws popup  : $(gsettings get org.gnome.shell.extensions.tiling-assistant tiling-popup-all-workspace)"
    echo "  touchpad click-meth  : $(gsettings get org.gnome.desktop.peripherals.touchpad click-method)"
    echo "  touchpad natural     : $(gsettings get org.gnome.desktop.peripherals.touchpad natural-scroll)"
    echo "  touchpad speed       : $(gsettings get org.gnome.desktop.peripherals.touchpad speed)"
    echo "  touchpad DWT         : $(gsettings get org.gnome.desktop.peripherals.touchpad disable-while-typing)"
    echo "  input-sources        : $(gsettings get org.gnome.desktop.input-sources sources)"
    echo "  app-folders          : $(gsettings get org.gnome.desktop.app-folders folder-children)"
    echo "  favorite-apps        : $(gsettings get org.gnome.shell favorite-apps)"
    echo "  enabled extensions   : $(gnome-extensions list --enabled 2>/dev/null | tr '\n' ', ')"
  else
    echo "  [SKIP] DBUS_SESSION_BUS_ADDRESS unset — run inside active GNOME Wayland session for live values."
  fi
  echo "  GTK3/4 traffic CSS   : $(for v in 3 4; do [[ -f "${HOME}/.config/gtk-${v}.0/hellskitchen-window-controls.css" ]] && echo "GTK${v}:PRESENT" || echo "GTK${v}:absent"; done | tr '\n' ' ')"
  echo "  Nautilus bookmarks   : $([[ -f "${HOME}/.config/gtk-3.0/bookmarks" ]] && wc -l < "${HOME}/.config/gtk-3.0/bookmarks" || echo 'absent')"
  echo "  Noto Bengali fonts   : $(fc-list :lang=bn family 2>/dev/null | sort -u | tr '\n' ', ')"

  echo ""
  echo "=== 7. Done ==="
  echo "Report saved: ${OUT}"
  echo "ZERO changes made. Review before deciding cleanup or starting Phase 20."
} | tee "${OUT}"
