#!/usr/bin/env bash
# HellsKitchen OS — Antigravity IDE Sandbox Repair Verification (Non-Root, Read-Only)
# Optional --launch-test starts /opt/antigravity-ide/antigravity-ide as normal user briefly
# to check stderr for sandbox/trace-trap crashes (never runs as root, never claims GUI success).
set -uo pipefail

LAUNCH_TEST=0
[[ "${1:-}" == "--launch-test" ]] && LAUNCH_TEST=1

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this verification as root." >&2
  exit 1
fi

PASS=0
FAIL=0
WARN=0
ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

TARGET_DIR="/opt/antigravity-ide"
BIN="${TARGET_DIR}/antigravity-ide"
SANDBOX="${TARGET_DIR}/chrome-sandbox"
DESKTOP_FILE="${HOME}/.local/share/applications/antigravity-ide.desktop"
APP_BIN="/opt/Antigravity/antigravity-app"

echo "=== 1. Protected /opt/antigravity-ide Ownership & Sandbox ==="
if [[ -d "${TARGET_DIR}" ]]; then
  DIR_META="$(stat -c '%U:%G:%a' "${TARGET_DIR}")"
  if [[ "${DIR_META}" == "root:root:755" ]]; then
    ok "${TARGET_DIR} owner/mode = ${DIR_META} (non-user-writable)"
  else
    bad "${TARGET_DIR} owner/mode = ${DIR_META} (expected root:root:755)"
  fi
else
  bad "${TARGET_DIR} missing"
fi

if [[ -x "${BIN}" ]]; then
  BIN_META="$(stat -c '%U:%G:%a' "${BIN}")"
  [[ "${BIN_META}" == root:root:* ]] && ok "${BIN} executable (${BIN_META})" || bad "${BIN} owner unexpected (${BIN_META})"
else
  bad "${BIN} missing or not executable"
fi

HAS_AA=0
if [[ -f /etc/apparmor.d/antigravity-ide ]]; then
  HAS_AA=1
fi

if [[ -f "${SANDBOX}" ]]; then
  SB_META="$(stat -c '%U:%G:%a' "${SANDBOX}")"
  if [[ "${SB_META}" == "root:root:755" && "${HAS_AA}" -eq 1 ]]; then
    ok "${SANDBOX} = ${SB_META} (NO setuid bit — least privilege with AppArmor userns profile)"
  elif [[ "${SB_META}" == "root:root:4755" ]]; then
    ok "${SANDBOX} = ${SB_META} (SUID root fallback in protected /opt)"
  elif [[ "${SB_META}" == "root:root:755" ]]; then
    warn "${SANDBOX} = ${SB_META} without AppArmor userns profile — namespace sandbox may fail"
  else
    bad "${SANDBOX} = ${SB_META} (expected root:root:755 with AppArmor, or root:root:4755 fallback)"
  fi
else
  warn "${SANDBOX} absent (relying solely on AppArmor userns profile)"
fi

OPT_OPTS="$(findmnt -T /opt -n -o OPTIONS 2>/dev/null || echo '')"
if echo ",${OPT_OPTS}," | grep -q ",nosuid,"; then
  if [[ "${HAS_AA}" -eq 1 ]]; then
    ok "/opt mount has nosuid (fine for AppArmor userns sandbox; SUID fallback unavailable)"
  else
    bad "/opt mount has nosuid (${OPT_OPTS}) and no AppArmor userns profile"
  fi
else
  ok "/opt mount options healthy (${OPT_OPTS:-unknown})"
fi

echo ""
echo "=== 2. AppArmor & UserNS Preservation ==="
USERNS="$(sysctl -n kernel.apparmor_restrict_unprivileged_userns 2>/dev/null || echo '?')"
[[ "${USERNS}" == "1" ]] && ok "kernel.apparmor_restrict_unprivileged_userns = 1 (still enforced)" || warn "userns restriction = ${USERNS}"
if [[ "${HAS_AA}" -eq 1 ]]; then
  ok "Primary namespace profile /etc/apparmor.d/antigravity-ide present"
else
  warn "/etc/apparmor.d/antigravity-ide absent (setuid fallback would be needed)"
fi

echo ""
echo "=== 3. Working Antigravity App Preserved ==="
if [[ -x "${APP_BIN}" ]]; then
  ok "Working Antigravity App intact: ${APP_BIN}"
else
  warn "Working Antigravity App not visible at ${APP_BIN} (sandbox?)"
fi

echo ""
echo "=== 4. Desktop Launcher, Duplicate Check & Shortcuts ==="
if [[ -f "${DESKTOP_FILE}" ]]; then
  if grep -qF "Exec=${BIN}" "${DESKTOP_FILE}"; then
    ok "Launcher Exec points to ${BIN}"
  else
    bad "Launcher Exec does NOT point to ${BIN}"
  fi
  if grep -qi "no-sandbox" "${DESKTOP_FILE}"; then
    bad "FORBIDDEN '--no-sandbox' flag found in ${DESKTOP_FILE}!"
  else
    ok "No '--no-sandbox' flag in ${DESKTOP_FILE}"
  fi
  ICON_VAL="$(sed -n 's/^Icon=//p' "${DESKTOP_FILE}" | head -n1)"
  if [[ -f "${ICON_VAL}" || "${ICON_VAL}" == "applications-development" ]]; then
    ok "Launcher Icon valid: ${ICON_VAL}"
  else
    warn "Launcher Icon path not found: ${ICON_VAL}"
  fi
else
  bad "Desktop launcher missing: ${DESKTOP_FILE}"
fi

DUP_CNT="$(grep -rlE "^Name=Antigravity IDE$" "${HOME}/.local/share/applications" /usr/share/applications 2>/dev/null | wc -l || true)"
[[ "${DUP_CNT}" -le 1 ]] && ok "No duplicate 'Antigravity IDE' launchers (count=${DUP_CNT})" || warn "Multiple 'Antigravity IDE' launchers found (${DUP_CNT})"

if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  SC_IDE="$(gsettings get org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-antigravity-ide/ command 2>/dev/null || echo '')"
  [[ "${SC_IDE}" == "'${BIN}'" ]] && ok "Super+Shift+I -> ${SC_IDE}" || warn "Super+Shift+I command = ${SC_IDE}"
  SC_APP="$(gsettings get org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-antigravity/ command 2>/dev/null || echo '')"
  [[ "${SC_APP}" == "'${APP_BIN}'" ]] && ok "Super+Shift+A preserved -> ${SC_APP}" || warn "Super+Shift+A command = ${SC_APP}"
  BL="$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null || echo '')"
  [[ "${BL}" == "':minimize,maximize,close'" ]] && ok "Native right-side layout preserved: ${BL}" || warn "button-layout = ${BL}"
else
  warn "DBUS_SESSION_BUS_ADDRESS unset — shortcut & button-layout checks skipped."
fi

echo ""
echo "=== 5. Previous User Installation & Traffic-Light CSS ==="
if [[ -d "${HOME}/.local/opt/antigravity-ide" ]]; then
  ok "Old ~/.local/opt/antigravity-ide preserved for safety until manual confirmation"
fi
for ver in 3 4; do
  f="${HOME}/.config/gtk-${ver}.0/hellskitchen-window-controls.css"
  [[ -f "${f}" ]] && warn "Phase 19A traffic-light CSS still present at ${f} (remove via 19-window-controls-rollback.sh --colors-only)" || ok "GTK${ver} traffic-light CSS absent (native buttons)"
done

if [[ "${LAUNCH_TEST}" -eq 1 ]]; then
  echo ""
  echo "=== 6. Live Startup Test (6-second check, non-root) ==="
  LOG_TMP="$(mktemp)"
  trap 'rm -f "${LOG_TMP}"' EXIT
  "${BIN}" >"${LOG_TMP}" 2>&1 &
  IDE_PID=$!
  sleep 6
  if kill -0 "${IDE_PID}" 2>/dev/null; then
    if grep -qiE "FATAL:sandbox|setuid_sandbox_host|Trace/breakpoint trap" "${LOG_TMP}"; then
      bad "Sandbox error detected in startup output!"
      cat "${LOG_TMP}" | tail -n 20
    else
      ok "Process stayed alive 6s (PID ${IDE_PID}) using active sandbox with zero FATAL errors."
    fi
  else
    wait "${IDE_PID}" || true
    bad "IDE exited within 6s!"
    cat "${LOG_TMP}" | tail -n 25
  fi
fi

echo ""
echo "Note: Visually confirm the Antigravity IDE window opens cleanly without sandbox errors."
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
