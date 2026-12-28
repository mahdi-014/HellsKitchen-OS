#!/usr/bin/env bash
# HellsKitchen OS — Phase 15: Clipboard Indicator Privacy-First Configuration
# Extension: https://extensions.gnome.org/extension/779/clipboard-indicator/ (Tudmotu)
# Verifies GNOME Shell 50 compatibility, applies privacy-safe defaults where supported,
# NEVER reads or exports clipboard contents, NEVER runs as root.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

EXT_UUID="clipboard-indicator@tudmotu.com"
EXT_DIR=""
for c in "${HOME}/.local/share/gnome-shell/extensions/${EXT_UUID}" "/usr/share/gnome-shell/extensions/${EXT_UUID}"; do
  [[ -d "${c}" ]] && EXT_DIR="${c}" && break
done

if [[ -z "${EXT_DIR}" ]]; then
  echo "INFO: '${EXT_UUID}' is NOT installed yet."
  echo "Install it safely via the existing Extension Manager:"
  echo "  Open Extension Manager -> Browse -> 'Clipboard Indicator' by Tudmotu"
  echo "  (https://extensions.gnome.org/extension/779/clipboard-indicator/ — v71+ supports GNOME 50!)"
  echo "Then re-run: $0"
  exit 0
fi

META="${EXT_DIR}/metadata.json"
if ! python3 - "${META}" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
vers = [str(v) for v in m.get("shell-version", [])]
print("Clipboard Indicator version:", m.get("version", "unknown"))
print("Declared shell-version     :", ", ".join(vers))
sys.exit(0 if any(v == "50" or v.startswith("50.") for v in vers) else 2)
PY
then
  echo "ERROR: Installed Clipboard Indicator does NOT declare GNOME Shell 50 support. Aborting safely." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside active GNOME session." >&2
  exit 1
fi

GS_ARGS=()
[[ -f "${EXT_DIR}/schemas/gschemas.compiled" ]] && GS_ARGS=(--schemadir "${EXT_DIR}/schemas")
SCHEMA="org.gnome.shell.extensions.clipboard-indicator"

BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase15-clipboard-latest.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
STATE_FILE="${BACKUP_DIR}/phase15-clipboard-${STAMP}.tsv"

SAVE_STATE=1
[[ -f "${LATEST_PTR}" && -f "$(cat "${LATEST_PTR}")" ]] && SAVE_STATE=0

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  mkdir -p "${BACKUP_DIR}"
  echo "# Phase 15 Clipboard Indicator Pre-Change Settings" > "${STATE_FILE}"
fi

apply_key() {
  local key="$1" val="$2" label="$3"
  if ! gsettings "${GS_ARGS[@]}" list-keys "${SCHEMA}" 2>/dev/null | grep -qx "${key}"; then
    echo "INFO (unsupported key skipped): ${SCHEMA}.${key}"
    return 0
  fi
  local cur
  cur="$(gsettings "${GS_ARGS[@]}" get "${SCHEMA}" "${key}")"
  if [[ "${cur}" == "${val}" ]]; then
    echo "OK (already set): ${label} -> ${val}"
    return 0
  fi
  if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
    printf '%s\t%s\n' "${key}" "${cur}" >> "${STATE_FILE}"
  fi
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] SET: ${label} (${key}): ${cur} -> ${val}"
  else
    gsettings "${GS_ARGS[@]}" set "${SCHEMA}" "${key}" "${val}"
    echo "APPLIED: ${label} (${key}) -> ${val}"
  fi
}

echo "=== Applying Privacy-First Clipboard Indicator Settings ==="
apply_key "history-size" "30" "History limit = 30"
apply_key "display-mode" "0" "Minimal icon-only top panel (hide contents)"
apply_key "preview-size" "30" "Compact menu preview"
apply_key "cache-only-favorites" "true" "Disable persistent history (RAM-only except favorites)"
apply_key "cache-images" "false" "Disable image caching"
apply_key "keep-selected-on-clear" "false" "Clean clear behavior"
apply_key "clear-on-boot" "true" "Auto-clear history on boot/login"
apply_key "strip-text" "true" "Strip formatting (prefer plain text)"
apply_key "enable-keybindings" "true" "Allow shortcut toggle"

echo ""
echo "=== Super+V Conflict Check ==="
MSG_TRAY="$(gsettings get org.gnome.shell.keybindings toggle-message-tray 2>/dev/null || echo '@as []')"
if echo "${MSG_TRAY}" | grep -qi '<Super>v'; then
  echo "SKIP (CONFLICT): Super+V is reserved by GNOME 'toggle-message-tray' (${MSG_TRAY})."
  echo "RECOMMENDED ALTERNATIVE: Open Extension Manager -> Clipboard Indicator -> Settings -> Toggle menu:"
  echo "  Set 'Super + Shift + V' (or 'Ctrl + Alt + V'). Existing Super+V preserved untouched!"
else
  apply_key "toggle-menu" "['<Super>v']" "Toggle clipboard menu (Super+V)"
fi

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  echo "${STATE_FILE}" > "${LATEST_PTR}"
fi

if [[ "${DRY_RUN}" -eq 0 ]] && command -v gnome-extensions >/dev/null 2>&1; then
  gnome-extensions enable "${EXT_UUID}"
  echo "ENABLED: ${EXT_UUID}"
fi

echo ""
echo "PRIVACY NOTE: Even with persistent cache disabled, copied passwords stay in RAM until cleared/overwritten."
echo "Use Clipboard Indicator's 'Private Mode' before copying sensitive secrets! (See docs/CLIPBOARD_PRIVACY.md.)"
