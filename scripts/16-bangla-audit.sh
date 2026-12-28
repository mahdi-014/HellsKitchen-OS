#!/usr/bin/env bash
# HellsKitchen OS — Phase 16: Read-Only Bangla Language, IBus & Font Audit
set -uo pipefail

echo "=== 1. IBus & Input Method Packages ==="
for pkg in ibus ibus-gtk ibus-gtk3 ibus-gtk4 ibus-avro ibus-m17n fcitx5 openbangla-keyboard; do
  if dpkg-query -W -f='${Status}\n' "${pkg}" 2>/dev/null | grep -q 'install ok installed'; then
    echo "[INSTALLED] ${pkg} ($(dpkg-query -W -f='${Version}' "${pkg}"))"
  else
    echo "[ABSENT]    ${pkg}"
  fi
done

echo ""
echo "=== 2. Official APT Availability (ibus-avro) ==="
apt-cache policy ibus-avro 2>/dev/null | grep -E 'Installed:|Candidate:|http' || true

echo ""
echo "=== 3. Active GNOME Input Sources & Super+Space ==="
if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "sources             : $(gsettings get org.gnome.desktop.input-sources sources)"
  echo "switch-input-source : $(gsettings get org.gnome.desktop.wm.keybindings switch-input-source)"
  echo "system locale       : ${LANG:-unset}"
else
  echo "D-Bus unavailable in this environment (run on host for live input sources)."
fi

echo ""
echo "=== 4. Installed Bengali Fonts & Fontconfig Fallbacks ==="
fc-list :lang=bn family file 2>/dev/null | sort -u || true
echo "--- Fallback Resolution ---"
echo "sans-serif:lang=bn -> $(fc-match 'sans-serif:lang=bn')"
echo "serif:lang=bn      -> $(fc-match 'serif:lang=bn')"
echo "monospace:lang=bn  -> $(fc-match 'monospace:lang=bn')"
echo "Inter (preserved)  -> $(fc-match 'Inter')"
echo "JetBrains Mono     -> $(fc-match 'JetBrains Mono')"

echo ""
echo "=== 5. Discovered Avro IBus Engine (if installed) ==="
if compgen -G "/usr/share/ibus/component/*avro*.xml" >/dev/null; then
  grep -iE '<name>' /usr/share/ibus/component/*avro*.xml | sed 's/^[[:space:]]*//'
else
  echo "(No Avro IBus component XML installed yet.)"
fi
