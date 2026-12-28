#!/usr/bin/env bash
# HellsKitchen OS — Phase 15: Daily App Keyboard Shortcuts (Conflict-Safe)
# Proposed:
#   Super + Shift + O = Obsidian
#   Super + Shift + W = WhatsApp (Brave Web App)
#   Super + Shift + T = Telegram Desktop
#   Super + Shift + L = LocalSend
#   Super + V         = Checked against GNOME toggle-message-tray (SKIPPED if occupied!)
# Preserves ALL existing Phase 10 & Phase 14 shortcuts.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside active GNOME session." >&2
  exit 1
fi

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase15-shortcuts-latest.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="${BACKUP_DIR}/phase15-shortcuts-${STAMP}.orig"

if [[ "${DRY_RUN}" -eq 0 && ! -f "${LATEST_PTR}" ]]; then
  mkdir -p "${BACKUP_DIR}"
  gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings > "${BACKUP_FILE}"
  echo "${BACKUP_FILE}" > "${LATEST_PTR}"
  echo "Saved backup: ${BACKUP_FILE}"
fi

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
def norm(v):
    v = v.strip()
    if v.startswith("@as"): return []
    try:
        p = ast.literal_eval(v)
        return [str(x) for x in p if x] if isinstance(p, list) else ([str(p)] if p else [])
    except Exception: return []
try:
    raw = subprocess.check_output(["gsettings", "get", "org.gnome.settings-daemon.plugins.media-keys", "custom-keybindings"], text=True, stderr=subprocess.DEVNULL)
    for p in norm(raw):
        if p == ignore_p: continue
        b = subprocess.check_output(["gsettings", "get", f"org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:{p}", "binding"], text=True, stderr=subprocess.DEVNULL).strip().strip("'")
        if b.lower() == target: print(f"custom:{p}")
except Exception: pass
for s in schemas:
    try:
        out = subprocess.check_output(["gsettings", "list-recursively", s], text=True, stderr=subprocess.DEVNULL)
    except Exception: continue
    for line in out.splitlines():
        parts = line.split(" ", 2)
        if len(parts) != 3: continue
        sc, k, val = parts
        if sc == "org.gnome.shell.extensions.dash-to-dock" and k != "shortcut" and "hotkey" not in k: continue
        for item in norm(val):
            if item.lower() == target: print(f"{sc}.{k}")
PY
}

register() {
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
if p not in items: items.append(p)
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

echo "=== Registering Conflict-Free Phase 15 Shortcuts ==="
command -v obsidian >/dev/null 2>&1 \
  && register "obsidian" "Obsidian" "$(command -v obsidian)" "<Super><Shift>o" \
  || echo "SKIP: Obsidian not installed yet (Super+Shift+O reserved)."

BRAVE_BIN="$(command -v brave-browser || command -v brave || true)"
[[ -n "${BRAVE_BIN}" && -f "${HOME}/.local/share/applications/hellskitchen-whatsapp.desktop" ]] \
  && register "whatsapp" "WhatsApp" "${BRAVE_BIN} --app=https://web.whatsapp.com/ --class=WhatsAppWebApp" "<Super><Shift>w" \
  || echo "SKIP: WhatsApp launcher not ready yet (Super+Shift+W reserved)."

[[ -x "${HOME}/.local/opt/telegram/Telegram" ]] \
  && register "telegram" "Telegram Desktop" "${HOME}/.local/opt/telegram/Telegram" "<Super><Shift>t" \
  || echo "SKIP: Telegram Desktop not installed yet (Super+Shift+T reserved)."

(command -v localsend_app >/dev/null 2>&1 || command -v localsend >/dev/null 2>&1) \
  && register "localsend" "LocalSend" "$(command -v localsend_app || command -v localsend)" "<Super><Shift>l" \
  || echo "SKIP: LocalSend not installed yet (Super+Shift+L reserved)."

echo ""
echo "=== Super+V Check ==="
CV="$(has_conflict "<Super>v" "")"
if [[ -n "${CV}" ]]; then
  echo "SKIP (CONFLICT): Super+V is reserved by ${CV} — preserved untouched!"
  echo "Recommended Clipboard Indicator shortcut: Super+Shift+V (or Ctrl+Alt+V)."
else
  echo "INFO: Super+V is free — configure inside Clipboard Indicator via 15-clipboard-setup.sh."
fi
