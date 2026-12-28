#!/usr/bin/env bash
# HellsKitchen OS — Phase 09B: Subtle Glass Effects (Blur my Shell)
# STRICTLY restricts static blur to Top Panel and Ubuntu Dock ONLY.
# Explicitly disables blur on applications, terminal, overview, lockscreen,
# screenshots, appfolder, window-list, coverflow, and popups where supported.
# NEVER downloads unverified remote scripts. NEVER runs as root/sudo.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Previewing Phase 09B (Glass Effects) — no changes written."
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

EXT_UUID="blur-my-shell@aunetx"
EXT_DIR=""
for candidate in \
  "${HOME}/.local/share/gnome-shell/extensions/${EXT_UUID}" \
  "/usr/share/gnome-shell/extensions/${EXT_UUID}"; do
  if [[ -d "${candidate}" ]]; then
    EXT_DIR="${candidate}"
    break
  fi
done

if [[ -z "${EXT_DIR}" ]]; then
  echo "INFO: '${EXT_UUID}' is NOT installed yet."
  echo "Install it safely as a user extension using ONE of:"
  echo "  1) Official Extension Manager: sudo apt install gnome-shell-extension-manager"
  echo "     Then search 'Blur my Shell' (by aunetx) and install."
  echo "  2) Browser: https://extensions.gnome.org/extension/3193/blur-my-shell/"
  echo "Then re-run: /home/mahdi/Ubuntu-Setup/scripts/09-glass-effects.sh"
  exit 0
fi

# Verify GNOME Shell 50 compatibility from extension metadata.json.
META="${EXT_DIR}/metadata.json"
if [[ ! -f "${META}" ]]; then
  echo "ERROR: Missing metadata.json in ${EXT_DIR}" >&2
  exit 1
fi

if ! python3 - "${META}" <<'PY'
import json, sys
meta = json.load(open(sys.argv[1]))
vers = [str(v) for v in meta.get("shell-version", [])]
print("Blur my Shell version :", meta.get("version", "unknown"))
print("Declared shell-version:", ", ".join(vers))
ok = any(v == "50" or v.startswith("50.") for v in vers)
sys.exit(0 if ok else 2)
PY
then
  echo "ERROR: Installed Blur my Shell does NOT declare GNOME Shell 50 compatibility. Aborting safely." >&2
  exit 1
fi

if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS is unset. Run inside your active GNOME Wayland session." >&2
  exit 1
fi

# Record lightweight pre-blur performance baseline.
LOG_DIR="/home/mahdi/Ubuntu-Setup/logs"
STAMP="$(date +%Y%m%d-%H%M%S)"
if [[ "${DRY_RUN}" -eq 0 ]]; then
  mkdir -p "${LOG_DIR}"
  {
    echo "# Phase 09B Pre-Blur Performance Baseline (${STAMP})"
    echo "DATE: $(date -Is)"
    echo "FREE_MEM:"
    free -h 2>/dev/null || true
    echo "GNOME_SHELL_RSS_KB: $(ps -C gnome-shell -o rss= 2>/dev/null | xargs || echo 'N/A')"
    echo "THERMALS:"
    for z in /sys/class/thermal/thermal_zone*; do
      [[ -r "${z}/type" && -r "${z}/temp" ]] && echo "  $(cat "${z}/type"): $(cat "${z}/temp") mC"
    done
  } > "${LOG_DIR}/phase09-perf-baseline-${STAMP}.txt"
  echo "Recorded pre-blur baseline: ${LOG_DIR}/phase09-perf-baseline-${STAMP}.txt"
fi

# Determine gsettings command (use --schemadir when user extension schema is local).
GS_ARGS=()
if [[ -d "${EXT_DIR}/schemas" && -f "${EXT_DIR}/schemas/gschemas.compiled" ]]; then
  GS_ARGS=(--schemadir "${EXT_DIR}/schemas")
fi

gs_cmd() {
  gsettings "${GS_ARGS[@]}" "$@"
}

# Save original state for independent rollback.
BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"
LATEST_PTR="${BACKUP_DIR}/phase09-glass-latest.path"
EXT_PTR="${BACKUP_DIR}/phase09-glass-ext-latest.path"
STATE_FILE="${BACKUP_DIR}/phase09-glass-state-${STAMP}.tsv"
EXT_STATE_FILE="${BACKUP_DIR}/phase09-glass-ext-${STAMP}.state"

SAVE_STATE=1
if [[ -f "${LATEST_PTR}" ]]; then
  EXISTING_STATE="$(cat "${LATEST_PTR}")"
  if [[ -f "${EXISTING_STATE}" ]]; then
    SAVE_STATE=0
    echo "INFO: Existing Phase 09B rollback state preserved: ${EXISTING_STATE}"
  fi
fi

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  mkdir -p "${BACKUP_DIR}"
  {
    echo "# HellsKitchen OS Phase 09B Pre-Change State (${STAMP})"
    echo "# Format: SCHEMA<TAB>KEY<TAB>MODE(EXPLICIT|UNSET)<TAB>ORIGINAL_VALUE"
  } > "${STATE_FILE}"
  if gnome-extensions list --enabled 2>/dev/null | grep -qx "${EXT_UUID}"; then
    echo "enabled" > "${EXT_STATE_FILE}"
  else
    echo "disabled" > "${EXT_STATE_FILE}"
  fi
fi

record_original() {
  local schema="$1" key="$2" path orig_dconf orig_val
  if [[ "${DRY_RUN}" -eq 1 || "${SAVE_STATE}" -eq 0 ]]; then
    return 0
  fi
  if grep -qP "^\Q${schema}\E\t\Q${key}\E\t" "${STATE_FILE}" 2>/dev/null; then
    return 0
  fi
  path="/$(echo "${schema}" | tr '.' '/')/${key}"
  orig_dconf="$(dconf read "${path}" 2>/dev/null || true)"
  if [[ -z "${orig_dconf}" ]]; then
    orig_val="$(gs_cmd get "${schema}" "${key}" 2>/dev/null || echo "")"
    printf '%s\t%s\tUNSET\t%s\n' "${schema}" "${key}" "${orig_val}" >> "${STATE_FILE}"
  else
    printf '%s\t%s\tEXPLICIT\t%s\n' "${schema}" "${key}" "${orig_dconf}" >> "${STATE_FILE}"
  fi
}

CHANGES=0
SKIPPED=0
UNSUPPORTED=()

apply_key() {
  local schema="$1" key="$2" value="$3" label="$4"
  if ! gs_cmd list-keys "${schema}" >/dev/null 2>&1; then
    UNSUPPORTED+=("${schema} (schema absent)")
    return 0
  fi
  if ! gs_cmd list-keys "${schema}" | grep -qx "${key}"; then
    UNSUPPORTED+=("${schema}.${key} (key absent)")
    return 0
  fi
  local current
  current="$(gs_cmd get "${schema}" "${key}" 2>/dev/null || echo "")"
  if [[ "${current}" == "${value}" ]]; then
    SKIPPED=$((SKIPPED + 1))
    echo "OK (already set): ${label} -> ${value}"
    return 0
  fi
  record_original "${schema}" "${key}"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] SET: ${label} (${schema}.${key}): ${current} -> ${value}"
  else
    gs_cmd set "${schema}" "${key}" "${value}"
    echo "APPLIED: ${label} (${schema}.${key}): ${current} -> ${value}"
  fi
  CHANGES=$((CHANGES + 1))
}

BASE="org.gnome.shell.extensions.blur-my-shell"

echo "=== Configuring Blur my Shell (Static Blur: Panel + Dock ONLY) ==="
# Top Panel — subtle dark translucent static blur
apply_key "${BASE}.panel" "blur" "true" "Enable top panel blur"
apply_key "${BASE}.panel" "static-blur" "true" "Top panel static blur"
apply_key "${BASE}.panel" "sigma" "20" "Top panel blur sigma"
apply_key "${BASE}.panel" "brightness" "0.60" "Top panel brightness"
apply_key "${BASE}.panel" "override-background" "true" "Top panel override background"
apply_key "${BASE}.panel" "style-panel" "2" "Top panel dark glass style"
apply_key "${BASE}.panel" "override-background-dynamically" "true" "Opaque panel when maximized"
apply_key "${BASE}.panel" "unblur-in-overview" "false" "Consistent panel in overview"

# Ubuntu Dock — subtle frosted static blur (blue-grey tint kept from Ubuntu Dock)
apply_key "${BASE}.dash-to-dock" "blur" "true" "Enable dock blur"
apply_key "${BASE}.dash-to-dock" "static-blur" "true" "Dock static blur"
apply_key "${BASE}.dash-to-dock" "sigma" "24" "Dock blur sigma"
apply_key "${BASE}.dash-to-dock" "brightness" "0.62" "Dock brightness"
apply_key "${BASE}.dash-to-dock" "override-background" "false" "Preserve Ubuntu Dock blue-grey tint"
apply_key "${BASE}.dash-to-dock" "unblur-in-overview" "true" "Lighter overview"

# Explicitly DISABLE all unnecessary/expensive blur components
apply_key "${BASE}.applications" "blur" "false" "DISABLE app/terminal/editor blur"
apply_key "${BASE}.overview" "blur" "false" "DISABLE overview blur"
apply_key "${BASE}.appfolder" "blur" "false" "DISABLE appfolder blur"
apply_key "${BASE}.lockscreen" "blur" "false" "DISABLE lockscreen blur"
apply_key "${BASE}.screenshot" "blur" "false" "DISABLE screenshot blur"
apply_key "${BASE}.window-list" "blur" "false" "DISABLE window-list blur"
apply_key "${BASE}.coverflow-alt-tab" "blur" "false" "DISABLE coverflow blur"
apply_key "${BASE}.hidetopbar" "compatibility" "false" "No hidetopbar hack"

# Enable extension after safe configuration
if command -v gnome-extensions >/dev/null 2>&1; then
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] ENABLE EXTENSION: ${EXT_UUID}"
  else
    gnome-extensions enable "${EXT_UUID}"
    echo "ENABLED: ${EXT_UUID}"
  fi
fi

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  echo "${STATE_FILE}" > "${LATEST_PTR}"
  echo "${EXT_STATE_FILE}" > "${EXT_PTR}"
  echo "Saved rollback state: ${STATE_FILE}"
fi

echo ""
echo "SUMMARY: Changes=${CHANGES} Skipped=${SKIPPED} UnsupportedKeys=${#UNSUPPORTED[@]}"
if [[ "${#UNSUPPORTED[@]}" -gt 0 ]]; then
  printf '  - %s\n' "${UNSUPPORTED[@]}"
fi
echo "Rollback blur alone anytime with: ./scripts/09-visual-rollback.sh --glass"
