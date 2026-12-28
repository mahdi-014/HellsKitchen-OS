#!/usr/bin/env bash
# HellsKitchen OS — Antigravity IDE Sandbox Repair: Read-Only Diagnostics
# Zero sudo. Zero modifications. Saves report under /home/mahdi/Ubuntu-Setup/logs/.
set -uo pipefail

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
LOG_DIR="${REPO_ROOT}/logs"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase19-ide-diagnostics-${STAMP}.txt"
mkdir -p "${LOG_DIR}"

{
  echo "============================================================"
  echo "HellsKitchen OS — Antigravity IDE Sandbox Diagnostics (${STAMP})"
  echo "============================================================"

  echo ""
  echo "=== 1. Existing Broken Standalone IDE (~/.local/opt/antigravity-ide) ==="
  OLD_DIR="${HOME}/.local/opt/antigravity-ide"
  if [[ -d "${OLD_DIR}" ]]; then
    ls -ld "${HOME}/.local" "${HOME}/.local/opt" "${OLD_DIR}" 2>&1 || true
    echo "Binaries & sandbox helper:"
    ls -la "${OLD_DIR}/antigravity-ide" "${OLD_DIR}/chrome-sandbox" 2>&1 || true
    if command -v file >/dev/null 2>&1 && [[ -f "${OLD_DIR}/antigravity-ide" ]]; then
      echo "Binary type: $(file -b "${OLD_DIR}/antigravity-ide")"
    fi
    if [[ -f "${OLD_DIR}/resources/app/product.json" ]]; then
      python3 - "${OLD_DIR}/resources/app/product.json" <<'PY' 2>/dev/null || true
import json, sys
p = json.load(open(sys.argv[1]))
for k in ("nameShort", "nameLong", "applicationName", "version", "ideVersion", "commit"):
    if k in p:
        print(f"  product.{k} = {p[k]}")
PY
    fi
  else
    echo "  [INFO] ${OLD_DIR} not present (or inaccessible)."
  fi

  echo ""
  echo "=== 2. Root-Managed Target (/opt/antigravity-ide) ==="
  if [[ -d "/opt/antigravity-ide" ]]; then
    ls -ld "/opt" "/opt/antigravity-ide" 2>&1 || true
    ls -la "/opt/antigravity-ide/antigravity-ide" "/opt/antigravity-ide/chrome-sandbox" 2>&1 || true
  else
    echo "  [INFO] /opt/antigravity-ide does not exist yet."
  fi

  echo ""
  echo "=== 3. Working Antigravity App (/opt/Antigravity) ==="
  echo "  dpkg antigravity-app : $(dpkg-query -W -f='${Status} ${Version}\n' antigravity-app 2>/dev/null || echo 'not installed')"
  echo "  dpkg antigravity     : $(dpkg-query -W -f='${Status} ${Version}\n' antigravity 2>/dev/null || echo 'not installed')"
  ls -ld /opt/Antigravity 2>&1 || true
  ls -la /opt/Antigravity/antigravity-app /opt/Antigravity/chrome-sandbox 2>&1 || true

  echo ""
  echo "=== 4. Filesystem Mount Flags (Check for nosuid) ==="
  findmnt -T "${HOME}" -o TARGET,SOURCE,FSTYPE,OPTIONS 2>&1 || true
  findmnt -T "/opt" -o TARGET,SOURCE,FSTYPE,OPTIONS 2>&1 || true

  echo ""
  echo "=== 5. Kernel UserNS & AppArmor Status ==="
  sysctl kernel.apparmor_restrict_unprivileged_userns kernel.unprivileged_userns_clone 2>&1 || true
  ls -la /etc/apparmor.d/*antigravity* 2>&1 || true
  if [[ -r /etc/apparmor.d/antigravity-app ]]; then
    echo "--- /etc/apparmor.d/antigravity-app ---"
    cat /etc/apparmor.d/antigravity-app
  fi
  echo "--- Recent AppArmor / antigravity-ide journal entries ---"
  if command -v journalctl >/dev/null 2>&1; then
    journalctl -b --no-pager 2>/dev/null | grep -iE "antigravity-ide|chrome-sandbox|apparmor.*antigravity" | tail -n 15 || echo "  (none or requires privilege)"
  fi

  echo ""
  echo "=== 6. Desktop Launchers & Duplicate Check ==="
  for d in "${HOME}/.local/share/applications" "/usr/share/applications" "/var/lib/snapd/desktop/applications"; do
    [[ -d "${d}" ]] || continue
    grep -rliE "antigravity" "${d}"/*.desktop 2>/dev/null | while read -r f; do
      echo "  Found: ${f}"
      grep -E "^(Name|Exec|Icon|StartupWMClass)=" "${f}" | sed 's/^/    /'
    done || true
  done

  echo ""
  echo "=== 7. Shortcuts & Dock Order ==="
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "  button-layout = $(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null || echo 'N/A')"
    echo "  favorite-apps = $(gsettings get org.gnome.shell favorite-apps 2>/dev/null || echo 'N/A')"
    python3 - <<'PY' 2>/dev/null || true
import ast, subprocess
raw = subprocess.check_output(["gsettings", "get", "org.gnome.settings-daemon.plugins.media-keys", "custom-keybindings"], text=True).strip()
if not raw.startswith("@as"):
    for p in ast.literal_eval(raw):
        if "antigravity" in p.lower():
            sc = f"org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:{p}"
            n = subprocess.check_output(["gsettings", "get", sc, "name"], text=True).strip()
            c = subprocess.check_output(["gsettings", "get", sc, "command"], text=True).strip()
            b = subprocess.check_output(["gsettings", "get", sc, "binding"], text=True).strip()
            print(f"  Shortcut {n}: bind={b} cmd={c}")
PY
  else
    echo "  [SKIP] DBUS_SESSION_BUS_ADDRESS unset."
  fi

  echo ""
  echo "=== 8. Local Downloaded Archives (~/Downloads) ==="
  ls -la "${HOME}/Downloads"/*[Aa]ntigravity* 2>/dev/null || echo "  (none found in ~/Downloads)"
  for a in "${HOME}/Downloads"/*[Aa]ntigravity*; do
    [[ -f "${a}" ]] && echo "  SHA256: $(sha256sum "${a}")"
  done

  echo ""
  echo "=== 9. Phase 19A Traffic-Light CSS Status ==="
  for ver in 3 4; do
    f="${HOME}/.config/gtk-${ver}.0/hellskitchen-window-controls.css"
    [[ -f "${f}" ]] && echo "  GTK${ver} traffic-light CSS: PRESENT (${f})" || echo "  GTK${ver} traffic-light CSS: absent (native)"
  done

  echo ""
  echo "Saved report: ${OUT}"
  echo "NO settings or files were modified."
} | tee "${OUT}"
