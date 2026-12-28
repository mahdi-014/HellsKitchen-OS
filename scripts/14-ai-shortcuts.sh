#!/usr/bin/env bash
# HellsKitchen OS — Phase 14: AI Keyboard Shortcuts (Conflict-Safe)
# Adds:
#   Super + Shift + C = ChatGPT Desktop
#   Super + Shift + G = Gemini (Brave Web App)
#   Super + Shift + I = Antigravity Standalone IDE
#   Super + Shift + H = GitHub website (xdg-open)
# Preserves ALL existing shortcuts (incl. Super+Enter, E, B, Shift+A, custom entries).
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

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase14-shortcuts-latest.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="${BACKUP_DIR}/phase14-shortcuts-${STAMP}.orig"

if [[ "${DRY_RUN}" -eq 0 && ! -f "${LATEST_PTR}" ]]; then
  mkdir -p "${BACKUP_DIR}"
  gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings > "${BACKUP_FILE}"
  echo "${BACKUP_FILE}" > "${LATEST_PTR}"
  echo "Saved original custom-keybindings backup: ${BACKUP_FILE}"
fi

# Exact binding conflict check across GNOME schemas + existing custom keybindings.
has_conflict() {
  local binding="$1" ignore_path="$2"
  python3 - "${binding}" "${ignore_path}" <<'PY'
import ast, subprocess, sys
target = sys.argv[1].lower()
ignore_p = sys.argv[2]
schemas = [
    "org.gnome.desktop.wm.keybindings",
    "org.gnome.shell.keybindings",
    "org.gnome.mutter.keybindings",
    "org.gnome.settings-daemon.plugins.media-keys",
    "org.gnome.shell.extensions.tiling-assistant",
    "org.gnome.shell.extensions.dash-to-dock",
]
def norm(val):
    val = val.strip()
    if val.startswith("@as"): return []
    try:
        p = ast.literal_eval(val)
        return [str(x) for x in p if x] if isinstance(p, list) else ([str(p)] if p else [])
    except Exception:
        return []
try:
    raw = subprocess.check_output(["gsettings", "get", "org.gnome.settings-daemon.plugins.media-keys", "custom-keybindings"], text=True, stderr=subprocess.DEVNULL)
    for p in norm(raw):
        if p == ignore_p: continue
        b = subprocess.check_output(["gsettings", "get", f"org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:{p}", "binding"], text=True, stderr=subprocess.DEVNULL).strip().strip("'")
        if b.lower() == target:
            print(f"custom:{p} = {b}")
except Exception:
    pass
for s in schemas:
    try:
        out = subprocess.check_output(["gsettings", "list-recursively", s], text=True, stderr=subprocess.DEVNULL)
    except Exception:
        continue
    for line in out.splitlines():
        parts = line.split(" ", 2)
        if len(parts) != 3: continue
        sc, k, val = parts
        if sc == "org.gnome.shell.extensions.dash-to-dock" and k != "shortcut" and "hotkey" not in k:
            continue
        for item in norm(val):
            if item.lower() == target:
                print(f"{sc}.{k} = {item}")
PY
}

register_shortcut() {
  local slug="$1" name="$2" cmd="$3" binding="$4"
  local path="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-${slug}/"
  local schema="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${path}"

  local conflict
  conflict="$(has_conflict "${binding}" "${path}")"
  if [[ -n "${conflict}" ]]; then
    echo "SKIP (CONFLICT): ${name} (${binding}) conflicts with ${conflict}"
    return 0
  fi

  local cur updated
  cur="$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)"
  updated="$(python3 - "${cur}" "${path}" <<'PY'
import ast, sys
raw, p = sys.argv[1].strip(), sys.argv[2]
items = [] if raw.startswith("@as") else [str(x) for x in ast.literal_eval(raw) if x]
if p not in items:
    items.append(p)
print("[" + ", ".join(repr(x) for x in items) + "]")
PY
)"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] REGISTER: ${name} | ${binding} | ${cmd}"
  else
    gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "${updated}"
    gsettings set "${schema}" name "${name}"
    gsettings set "${schema}" command "${cmd}"
    gsettings set "${schema}" binding "${binding}"
    echo "APPLIED: ${name} | ${binding} | ${cmd}"
  fi
}

echo "=== Registering Conflict-Free AI Shortcuts ==="

# 1. ChatGPT Desktop
if command -v chatgpt >/dev/null 2>&1; then
  register_shortcut "chatgpt" "ChatGPT Desktop" "$(command -v chatgpt)" "<Super><Shift>c"
else
  echo "SKIP: ChatGPT Desktop not installed yet (Super+Shift+C reserved for later)."
fi

# 2. Gemini (Brave Web App)
BRAVE_BIN="$(command -v brave-browser || command -v brave || true)"
if [[ -n "${BRAVE_BIN}" && -f "${HOME}/.local/share/applications/hellskitchen-gemini.desktop" ]]; then
  register_shortcut "gemini" "Gemini" "${BRAVE_BIN} --app=https://gemini.google.com/ --class=GeminiWebApp" "<Super><Shift>g"
else
  echo "SKIP: Brave/Gemini launcher not ready yet (Super+Shift+G reserved for later)."
fi

# 3. Antigravity Standalone IDE (NOT antigravity-app!)
# Prefer verified Exec= directly from ~/.local/share/applications/antigravity-ide.desktop.
IDE_BIN=""
IDE_DESKTOP="${HOME}/.local/share/applications/antigravity-ide.desktop"
if [[ -f "${IDE_DESKTOP}" ]]; then
  RAW_EXEC="$(grep -m1 '^Exec=' "${IDE_DESKTOP}" | sed 's/^Exec=//')"
  IDE_BIN="$(python3 - "${RAW_EXEC}" <<'PY'
import shlex, sys
parts = shlex.split(sys.argv[1])
print(parts[0] if parts else "")
PY
)"
fi
if [[ -z "${IDE_BIN}" || ! -x "${IDE_BIN}" ]]; then
  IDE_BIN="$(command -v antigravity || true)"
fi
if [[ -n "${IDE_BIN}" && -x "${IDE_BIN}" && "${IDE_BIN}" != /opt/Antigravity* ]]; then
  register_shortcut "antigravity-ide" "Antigravity IDE" "${IDE_BIN}" "<Super><Shift>i"
else
  echo "SKIP: Antigravity Standalone IDE executable not verified yet (run 14-antigravity-ide-fix.sh first)."
fi

# 4. GitHub website (always available via xdg-open)
if command -v xdg-open >/dev/null 2>&1; then
  register_shortcut "github" "GitHub" "xdg-open https://github.com" "<Super><Shift>h"
fi

echo ""
echo "Preserved: Super+Enter, Super+E, Super+B, Super+Shift+A (Antigravity App), Alt+F4, Super+Space."
