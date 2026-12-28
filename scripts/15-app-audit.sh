#!/usr/bin/env bash
# HellsKitchen OS — Phase 15: Read-Only Existing Daily Application Audit
set -uo pipefail

echo "=== 1. APT / dpkg Check ==="
for pkg in onlyoffice-desktopeditors libreoffice-core libreoffice-writer obsidian vlc localsend telegram-desktop gnome-sushi; do
  if dpkg-query -W -f='${Status}\n' "${pkg}" 2>/dev/null | grep -q 'install ok installed'; then
    echo "[INSTALLED] ${pkg} ($(dpkg-query -W -f='${Version}' "${pkg}"))"
  else
    echo "[ABSENT]    ${pkg}"
  fi
done

echo ""
echo "=== 2. Snap Check ==="
if command -v snap >/dev/null 2>&1 && snap list >/dev/null 2>&1; then
  snap list | grep -iE 'onlyoffice|libreoffice|obsidian|vlc|localsend|whatsapp|telegram|sushi' || echo "No matching snaps installed."
else
  ls -1 /var/lib/snapd/snaps/*.snap 2>/dev/null | xargs -r -n1 basename | grep -iE 'onlyoffice|libreoffice|obsidian|vlc|localsend|whatsapp|telegram|sushi' || echo "No matching snap files found."
fi

echo ""
echo "=== 3. Flatpak Check ==="
if command -v flatpak >/dev/null 2>&1; then
  flatpak list --app 2>/dev/null | grep -iE 'onlyoffice|libreoffice|obsidian|vlc|localsend|whatsapp|telegram' || echo "No matching flatpaks."
else
  echo "flatpak: not installed"
fi

echo ""
echo "=== 4. AppImage & User Opt Locations ==="
find "${HOME}/Applications" "${HOME}/.local/opt" "${HOME}/Downloads" -maxdepth 2 -iname '*.AppImage' 2>/dev/null || echo "No AppImages found."
ls -d "${HOME}/.local/opt/telegram"* 2>/dev/null || true

echo ""
echo "=== 5. Desktop Launchers ==="
ls /usr/share/applications/ /var/lib/snapd/desktop/applications/ "${HOME}/.local/share/applications/" 2>/dev/null \
  | grep -iE 'onlyoffice|libreoffice|obsidian|vlc|localsend|whatsapp|telegram|sushi' | sort -u || echo "No matching launchers."

echo ""
echo "=== 6. Bengali Font Availability ==="
fc-match "Noto Sans Bengali" 2>&1 || echo "fc-match unavailable"
echo "Architecture: $(uname -m)"
