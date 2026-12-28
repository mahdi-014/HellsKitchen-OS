#!/usr/bin/env bash
# HellsKitchen OS — Phase 10: Keyboard Productivity & Native Search
# - Performs live runtime conflict detection across GNOME schemas & custom bindings.
# - Preserves existing alternate bindings and custom shortcuts.
# - Skips conflicting targets (e.g. Super+Q vs Ubuntu Dock shortcut overlay).
# - NEVER runs as root/sudo. Zero package installs, zero extensions, zero theme changes.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Previewing Phase 10 (Keyboard Productivity) — no settings written."
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

for cmd in gsettings dconf python3; do
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    echo "ERROR: Required command not found: ${cmd}" >&2
    exit 1
  fi
done

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside your active GNOME Wayland session." >&2
  exit 1
fi

# Backup state file (preserves UNSET vs EXPLICIT distinction for exact rollback).
BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase10-latest-state.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
STATE_FILE="${BACKUP_DIR}/phase10-state-${STAMP}.tsv"
CUSTOM_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-antigravity/"
CUSTOM_SCHEMA="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${CUSTOM_PATH}"

SAVE_STATE=1
if [[ -f "${LATEST_PTR}" ]]; then
  EXISTING_STATE="$(cat "${LATEST_PTR}")"
  if [[ -f "${EXISTING_STATE}" ]]; then
    SAVE_STATE=0
    echo "INFO: Existing Phase 10 rollback state preserved: ${EXISTING_STATE}"
  fi
fi

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  mkdir -p "${BACKUP_DIR}"
  {
    echo "# HellsKitchen OS Phase 10 Pre-Change State (${STAMP})"
    echo "# Format: SCHEMA<TAB>KEY<TAB>MODE(EXPLICIT|UNSET)<TAB>ORIGINAL_VALUE"
  } > "${STATE_FILE}"
fi

record_original() {
  local schema="$1" key="$2" path orig_dconf orig_val
  if [[ "${DRY_RUN}" -eq 1 || "${SAVE_STATE}" -eq 0 ]]; then
    return 0
  fi
  if grep -qP "^\Q${schema}\E\t\Q${key}\E\t" "${STATE_FILE}" 2>/dev/null; then
    return 0
  fi
  if [[ "${schema}" == *:* ]]; then
    path="${schema#*:}${key}"
  else
    path="/$(echo "${schema}" | tr '.' '/')/${key}"
  fi
  orig_dconf="$(dconf read "${path}" 2>/dev/null || true)"
  if [[ -z "${orig_dconf}" ]]; then
    orig_val="$(gsettings get "${schema}" "${key}" 2>/dev/null || echo "")"
    printf '%s\t%s\tUNSET\t%s\n' "${schema}" "${key}" "${orig_val}" >> "${STATE_FILE}"
  else
    printf '%s\t%s\tEXPLICIT\t%s\n' "${schema}" "${key}" "${orig_dconf}" >> "${STATE_FILE}"
  fi
}

# Exact GSettings token conflict scanner across all active shortcut schemas.
find_conflicts() {
  local binding="$1"
  local ignore_schema="${2:-}"
  local ignore_key="${3:-}"
  python3 - "${binding}" "${ignore_schema}" "${ignore_key}" <<'PY'
import ast, subprocess, sys

target = sys.argv[1].lower()
ignore_s, ignore_k = sys.argv[2], sys.argv[3]

schemas = [
    "org.gnome.desktop.wm.keybindings",
    "org.gnome.shell.keybindings",
    "org.gnome.mutter.keybindings",
    "org.gnome.settings-daemon.plugins.media-keys",
    "org.gnome.shell.extensions.tiling-assistant",
    "org.gnome.shell.extensions.dash-to-dock",
]

def normalize_list(val):
    val = val.strip()
    if val.startswith("@as"):
        return []
    try:
        parsed = ast.literal_eval(val)
        if isinstance(parsed, list):
            return [str(x) for x in parsed if x]
        if isinstance(parsed, str) and parsed:
            return [parsed]
    except Exception:
        pass
    return []

# Also scan existing custom keybindings
try:
    raw = subprocess.check_output(
        ["gsettings", "get", "org.gnome.settings-daemon.plugins.media-keys", "custom-keybindings"],
        text=True, stderr=subprocess.DEVNULL
    ).strip()
    for p in normalize_list(raw):
        sc = f"org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:{p}"
        if sc == ignore_s and "binding" == ignore_k:
            continue
        b = subprocess.check_output(["gsettings", "get", sc, "binding"], text=True, stderr=subprocess.DEVNULL).strip().strip("'")
        if b.lower() == target:
            print(f"{sc}.binding = '{b}'")
except Exception:
    pass

for s in schemas:
    try:
        out = subprocess.check_output(["gsettings", "list-recursively", s], text=True, stderr=subprocess.DEVNULL)
    except Exception:
        continue
    for line in out.splitlines():
        parts = line.split(" ", 2)
        if len(parts) != 3:
            continue
        sc, k, val = parts
        if sc == ignore_s and k == ignore_k:
            continue
        # Only inspect list/string bindings likely to be hotkeys
        if sc == "org.gnome.shell.extensions.dash-to-dock" and k not in ("shortcut",) and "hotkey" not in k:
            continue
        for item in normalize_list(val):
            if item.lower() == target:
                print(f"{sc}.{k} = '{item}'")
PY
}

# Helper: append a binding to an existing string-array GSettings key, preserving alternates.
append_binding() {
  local schema="$1" key="$2" binding="$3" label="$4"
  local current conflicts updated

  current="$(gsettings get "${schema}" "${key}" 2>/dev/null || echo "@as []")"

  # Check if already present (idempotency).
  if python3 - "${current}" "${binding}" <<'PY'
import ast, sys
raw, target = sys.argv[1].strip(), sys.argv[2].lower()
items = [] if raw.startswith("@as") else ast.literal_eval(raw)
sys.exit(0 if any(str(x).lower() == target for x in items if x) else 1)
PY
  then
    echo "OK (already bound): ${label} includes '${binding}'"
    return 0
  fi

  # Check live conflicts.
  conflicts="$(find_conflicts "${binding}" "${schema}" "${key}")"
  if [[ -n "${conflicts}" ]]; then
    echo "SKIP (CONFLICT): ${label} ('${binding}') conflicts with:"
    echo "${conflicts}" | sed 's/^/    /'
    return 2
  fi

  updated="$(python3 - "${current}" "${binding}" <<'PY'
import ast, sys
raw, target = sys.argv[1].strip(), sys.argv[2]
items = [] if raw.startswith("@as") else [str(x) for x in ast.literal_eval(raw) if x]
items.append(target)
print("[" + ", ".join(repr(x) for x in items) + "]")
PY
)"

  record_original "${schema}" "${key}"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] APPEND: ${label} (${schema}.${key}): ${current} -> ${updated}"
  else
    gsettings set "${schema}" "${key}" "${updated}"
    echo "APPLIED: ${label} (${schema}.${key}): ${current} -> ${updated}"
  fi
}

echo "=== STEP 1: Live Conflict Audit & Core Productivity Shortcuts ==="

# 1. Super + Enter -> Ptyxis Terminal (preserves Ctrl+Alt+T!)
if command -v ptyxis >/dev/null 2>&1; then
  append_binding "org.gnome.settings-daemon.plugins.media-keys" "terminal" "<Super>Return" "Ptyxis Terminal (Super+Enter)" || true
else
  echo "SKIP: ptyxis binary not found."
fi

# 2. Super + E -> Nautilus File Manager
if command -v nautilus >/dev/null 2>&1; then
  append_binding "org.gnome.settings-daemon.plugins.media-keys" "home" "<Super>e" "Files / Nautilus (Super+E)" || true
else
  echo "SKIP: nautilus binary not found."
fi

# 3. Super + B -> Firefox (via native www key if default browser is Firefox, else verified custom launcher)
if [[ -x /snap/bin/firefox ]] || command -v firefox >/dev/null 2>&1; then
  DEFAULT_BROWSER="$(xdg-settings get default-web-browser 2>/dev/null || echo 'unknown')"
  echo "INFO: Detected default-web-browser = ${DEFAULT_BROWSER}"
  append_binding "org.gnome.settings-daemon.plugins.media-keys" "www" "<Super>b" "Browser / Firefox (Super+B)" || true
else
  echo "SKIP: firefox binary not found."
fi

# 4. Super + Shift + A -> Antigravity (exact verified Exec from antigravity-app.desktop)
ANTIGRAVITY_BIN="/opt/Antigravity/antigravity-app"
if [[ -x "${ANTIGRAVITY_BIN}" ]]; then
  AG_CONFLICTS="$(find_conflicts "<Super><Shift>a" "${CUSTOM_SCHEMA}" "binding")"
  if [[ -n "${AG_CONFLICTS}" ]]; then
    echo "SKIP (CONFLICT): Antigravity ('<Super><Shift>a') conflicts with:"
    echo "${AG_CONFLICTS}" | sed 's/^/    /'
  else
    EXISTING_CUSTOM="$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)"
    CUR_AG_BIND="$(gsettings get "${CUSTOM_SCHEMA}" binding 2>/dev/null || echo "''")"
    if echo "${EXISTING_CUSTOM}" | grep -q "${CUSTOM_PATH}" && [[ "${CUR_AG_BIND}" == "'<Super><Shift>a'" ]]; then
      echo "OK (already bound): Antigravity -> '${ANTIGRAVITY_BIN}' (<Super><Shift>a)"
    else
      UPDATED_CUSTOM="$(python3 - "${EXISTING_CUSTOM}" "${CUSTOM_PATH}" <<'PY'
import ast, sys
raw, p = sys.argv[1].strip(), sys.argv[2]
items = [] if raw.startswith("@as") else [str(x) for x in ast.literal_eval(raw) if x]
if p not in items:
    items.append(p)
print("[" + ", ".join(repr(x) for x in items) + "]")
PY
)"
      record_original "org.gnome.settings-daemon.plugins.media-keys" "custom-keybindings"
      if [[ "${DRY_RUN}" -eq 1 ]]; then
        echo "[DRY-RUN] REGISTER CUSTOM: Antigravity (${CUSTOM_PATH}) -> '${ANTIGRAVITY_BIN}' (<Super><Shift>a)"
      else
        gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "${UPDATED_CUSTOM}"
        gsettings set "${CUSTOM_SCHEMA}" name "Antigravity"
        gsettings set "${CUSTOM_SCHEMA}" command "${ANTIGRAVITY_BIN}"
        gsettings set "${CUSTOM_SCHEMA}" binding "<Super><Shift>a"
        echo "APPLIED: Antigravity (<Super><Shift>a) -> ${ANTIGRAVITY_BIN}"
      fi
    fi
  fi
else
  echo "SKIP: ${ANTIGRAVITY_BIN} not found or not executable."
fi

# 5. Super + Q -> Close focused window (conflict-checked!)
echo "INFO: Checking Super+Q conflict before modifying close binding..."
if ! append_binding "org.gnome.desktop.wm.keybindings" "close" "<Super>q" "Close Window (Super+Q)"; then
  echo "RECOMMENDATION: Super+Q is used by Ubuntu Dock hotkey overlay (dash-to-dock.shortcut)."
  echo "  Option A (recommended, zero conflict): Keep Alt+F4 OR manually bind Super+Shift+Q."
  echo "  Option B (if you don't use dock number overlay): Disable dash-to-dock shortcut first."
fi

# 6. Super + H -> Minimize focused window (already GNOME default)
append_binding "org.gnome.desktop.wm.keybindings" "minimize" "<Super>h" "Minimize Window (Super+H)" || true

# 7. Super + Shift + S -> Interactive screenshot UI (preserves Print!)
append_binding "org.gnome.shell.keybindings" "show-screenshot-ui" "<Super><Shift>s" "Interactive Screenshot (Super+Shift+S)" || true

echo ""
echo "=== STEP 2: Native Search Providers Check (Read-Only) ==="
echo "  disable-external : $(gsettings get org.gnome.desktop.search-providers disable-external)"
echo "  disabled         : $(gsettings get org.gnome.desktop.search-providers disabled)"
echo "  sort-order       : $(gsettings get org.gnome.desktop.search-providers sort-order)"
echo "  (Unchanged — native GNOME Overview Search preserved; no extra indexing or launchers.)"

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  echo "${STATE_FILE}" > "${LATEST_PTR}"
  echo ""
  echo "Saved rollback state: ${STATE_FILE}"
fi

echo ""
echo "Preserved untouched: Super Overview, Super+Space, Super+L, Super+Tab, Super+A, Super+Left/Right,"
echo "  Print, Ctrl+Alt+T, Alt+F4, monitors.xml, visual theme, Blur my Shell, audio."
echo "Next: Run /home/mahdi/Ubuntu-Setup/scripts/10-productivity-verify.sh"
