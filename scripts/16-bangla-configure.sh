#!/usr/bin/env bash
# HellsKitchen OS — Phase 16: Configure IBus Avro Input Source (Non-Root, Dynamic Engine ID)
# - Dynamically discovers actual installed Avro IBus engine ID (NEVER hardcoded!).
# - Preserves ALL existing English keyboard layouts & Super+Space switching.
# - Saves targeted rollback backup (UNSET vs EXPLICIT).
# - NEVER modifies system language, global env vars, fontconfig, desktop, or audio.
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

# Dynamically discover the actual installed IBus Avro engine identifier.
ENGINE_ID="$(python3 - <<'PY'
import glob, subprocess, xml.etree.ElementTree as ET

# Method 1: Parse official component XML installed by ibus-avro
for path in sorted(glob.glob("/usr/share/ibus/component/*avro*.xml")):
    try:
        root = ET.parse(path).getroot()
        for eng in root.findall(".//engine"):
            name = eng.findtext("name")
            if name and "avro" in name.lower():
                print(name.strip())
                raise SystemExit(0)
    except SystemExit:
        raise
    except Exception:
        continue

# Method 2: Fallback to live 'ibus list-engine'
try:
    out = subprocess.check_output(["ibus", "list-engine"], text=True, stderr=subprocess.DEVNULL)
    for line in out.splitlines():
        if "avro" in line.lower() and ":" in line:
            print(line.split(":")[0].strip())
            raise SystemExit(0)
except Exception:
    pass
PY
)"

if [[ -z "${ENGINE_ID}" ]]; then
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] INFO: ibus-avro not installed yet — engine ID will be discovered dynamically after install."
    echo "[DRY-RUN] Would back up org.gnome.desktop.input-sources.sources and append ('ibus', '<discovered-id>')."
    echo "[DRY-RUN] Preserves existing English layout(s) and Super+Space switching."
    exit 0
  fi
  echo "ERROR: Could not discover an installed Avro IBus engine ID." >&2
  echo "Install ibus-avro first: /home/mahdi/Ubuntu-Setup/scripts/16-bangla-install.sh" >&2
  exit 1
fi

echo "Discovered real Avro IBus engine ID: ${ENGINE_ID}"

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase16-input-latest.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
STATE_FILE="${BACKUP_DIR}/phase16-input-${STAMP}.tsv"

CUR_SOURCES="$(gsettings get org.gnome.desktop.input-sources sources)"
UPDATED_SOURCES="$(python3 - "${CUR_SOURCES}" "${ENGINE_ID}" <<'PY'
import ast, sys
raw, eid = sys.argv[1].strip(), sys.argv[2]
items = [] if raw.startswith("@a") else list(ast.literal_eval(raw))
target = ("ibus", eid)
if target in items:
    print("ALREADY_PRESENT")
else:
    items.append(target)
    print("[" + ", ".join(f"('{a}', '{b}')" for a, b in items) + "]")
PY
)"

if [[ "${UPDATED_SOURCES}" == "ALREADY_PRESENT" ]]; then
  echo "OK (already configured): ('ibus', '${ENGINE_ID}') already in input-sources."
  exit 0
fi

echo "Current sources : ${CUR_SOURCES}"
echo "Updated sources : ${UPDATED_SOURCES}"
echo "Super+Space     : $(gsettings get org.gnome.desktop.wm.keybindings switch-input-source) (preserved!)"

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Would back up prior state and set org.gnome.desktop.input-sources sources."
  exit 0
fi

if [[ ! -f "${LATEST_PTR}" ]]; then
  mkdir -p "${BACKUP_DIR}"
  ORIG_DCONF="$(dconf read /org/gnome/desktop/input-sources/sources 2>/dev/null || true)"
  if [[ -z "${ORIG_DCONF}" ]]; then
    printf 'UNSET\t%s\n' "${CUR_SOURCES}" > "${STATE_FILE}"
  else
    printf 'EXPLICIT\t%s\n' "${ORIG_DCONF}" > "${STATE_FILE}"
  fi
  echo "${STATE_FILE}" > "${LATEST_PTR}"
  echo "Saved targeted rollback state: ${STATE_FILE}"
fi

gsettings set org.gnome.desktop.input-sources sources "${UPDATED_SOURCES}"
echo "APPLIED: Added ('ibus', '${ENGINE_ID}') while preserving all existing layouts."

# Gently refresh IBus engine registry if running (no forced logout!).
if command -v ibus >/dev/null 2>&1 && pgrep -x ibus-daemon >/dev/null 2>&1; then
  ibus write-cache >/dev/null 2>&1 || true
  echo "NOTE: If Avro does not appear immediately in the top bar EN/BN indicator,"
  echo "      log out and log back into GNOME Wayland once (no reboot needed)."
fi
echo "Next: /home/mahdi/Ubuntu-Setup/scripts/16-bangla-verify.sh"
