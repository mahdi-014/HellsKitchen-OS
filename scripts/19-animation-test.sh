#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A.3 Controlled A/B Rendering & Animation Test Runner
# Captures FRESH journal errors per test window and restores exact original state afterward.
# NEVER permanently disables extensions. NEVER restarts GNOME Shell (no Alt+F2 r on Wayland).
# NEVER runs as root/sudo.
#
# Usage:
#   ./19-animation-test.sh --status          # Show current state / active test
#   ./19-animation-test.sh --start test0     # Baseline (no changes — just marks start time)
#   ./19-animation-test.sh --start test1     # Temp disable Blur my Shell ONLY
#   ./19-animation-test.sh --start test2     # Temp disable Tiling Assistant tile/untile anims ONLY
#   ./19-animation-test.sh --start test3     # Temp disable GNOME animations ONLY
#   ./19-animation-test.sh --start test4     # Temp disable Ubuntu Dock window previews ONLY
#   ./19-animation-test.sh --finish          # Log fresh journal counts since start + RESTORE state
#   ./19-animation-test.sh --restore         # Immediately restore original saved state
set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
LOG_DIR="${REPO_ROOT}/logs"
ACTIVE_FILE="${BACKUP_ROOT}/phase19a3-abtest-active.json"

ACTION=""
TEST_ID=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --status)  ACTION="status"; shift ;;
    --start)   ACTION="start"; TEST_ID="${2:-}"; shift 2 ;;
    --finish)  ACTION="finish"; shift ;;
    --restore) ACTION="restore"; shift ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

[[ -z "${ACTION}" ]] && ACTION="status"

require_dbus() {
  if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside your active GNOME Wayland session." >&2
    exit 1
  fi
}

print_manual_steps() {
  cat <<'STEPS'
Repeatable Manual Test Sequence (perform cleanly, ~45-60 seconds):
  1. Open Files.
  2. Open Terminal.
  3. Minimize and restore both from the Dock.
  4. Open a second Files window.
  5. Switch between Files previews from the Dock.
  6. Maximize and restore a window.
  7. Tile left (Super+Left) and tile right (Super+Right).
  8. Move a window between monitors (Super+Shift+Left/Right).
  9. Open and close GNOME Overview (Super).

When finished, run:
  /home/mahdi/Ubuntu-Setup/scripts/19-animation-test.sh --finish
STEPS
}

restore_state() {
  if [[ ! -f "${ACTIVE_FILE}" ]]; then
    echo "[INFO] No active A/B test state file to restore."
    return 0
  fi
  require_dbus
  python3 - "${ACTIVE_FILE}" <<'PY'
import json, subprocess, sys
st = json.load(open(sys.argv[1]))
if st.get("bms_was_enabled") is True:
    subprocess.run(["gnome-extensions", "enable", "blur-my-shell@aunetx"], check=False)
    print("  [RESTORED] blur-my-shell@aunetx -> enabled")
for entry in st.get("gsettings", []):
    sc, k, val = entry["schema"], entry["key"], entry["value"]
    subprocess.run(["gsettings", "set", sc, k, val], check=False)
    print(f"  [RESTORED] {sc}.{k} -> {val}")
PY
  rm -f "${ACTIVE_FILE}"
  echo "Original state restored cleanly."
}

case "${ACTION}" in
  status)
    if [[ -f "${ACTIVE_FILE}" ]]; then
      echo "ACTIVE A/B TEST:"
      cat "${ACTIVE_FILE}"
    else
      echo "No A/B test currently active."
    fi
    ;;

  start)
    if [[ -f "${ACTIVE_FILE}" ]]; then
      echo "ERROR: An A/B test is already active! Run --finish or --restore before starting another." >&2
      cat "${ACTIVE_FILE}" >&2
      exit 1
    fi
    case "${TEST_ID}" in
      test0|test1|test2|test3|test4) ;;
      *) echo "ERROR: Invalid test ID '${TEST_ID}'. Use: test0, test1, test2, test3, test4." >&2; exit 1 ;;
    esac
    require_dbus
    mkdir -p "${BACKUP_ROOT}" "${LOG_DIR}"
    START_TS="$(date '+%Y-%m-%d %H:%M:%S')"

    python3 - "${ACTIVE_FILE}" "${TEST_ID}" "${START_TS}" <<'PY'
import json, subprocess, sys
out_path, test_id, start_ts = sys.argv[1], sys.argv[2], sys.argv[3]
state = {"test_id": test_id, "start_ts": start_ts, "bms_was_enabled": None, "gsettings": []}

def gs_get(sc, k):
    return subprocess.check_output(["gsettings", "get", sc, k], text=True).strip()

def gs_set(sc, k, v):
    subprocess.check_call(["gsettings", "set", sc, k, v])

if test_id == "test0":
    print("[TEST 0 — BASELINE] No settings changed.")
elif test_id == "test1":
    en = subprocess.check_output(["gnome-extensions", "list", "--enabled"], text=True).splitlines()
    was = "blur-my-shell@aunetx" in en
    state["bms_was_enabled"] = was
    if was:
        subprocess.check_call(["gnome-extensions", "disable", "blur-my-shell@aunetx"])
        print("[TEST 1] Temporarily disabled blur-my-shell@aunetx ONLY.")
    else:
        print("[TEST 1] Note: blur-my-shell@aunetx was already disabled.")
elif test_id == "test2":
    for k in ("enable-tile-animations", "enable-untile-animations"):
        sc = "org.gnome.shell.extensions.tiling-assistant"
        orig = gs_get(sc, k)
        state["gsettings"].append({"schema": sc, "key": k, "value": orig})
        gs_set(sc, k, "false")
    print("[TEST 2] Temporarily disabled Tiling Assistant tile & untile animations ONLY.")
elif test_id == "test3":
    sc, k = "org.gnome.desktop.interface", "enable-animations"
    state["gsettings"].append({"schema": sc, "key": k, "value": gs_get(sc, k)})
    gs_set(sc, k, "false")
    print("[TEST 3] Temporarily disabled GNOME global animations ONLY.")
elif test_id == "test4":
    sc, k = "org.gnome.shell.extensions.dash-to-dock", "show-windows-preview"
    state["gsettings"].append({"schema": sc, "key": k, "value": gs_get(sc, k)})
    gs_set(sc, k, "false")
    print("[TEST 4] Temporarily disabled Ubuntu Dock show-windows-preview ONLY.")

with open(out_path, "w", encoding="utf-8") as f:
    json.dump(state, f, indent=2)
PY
    echo "Start timestamp recorded: ${START_TS}"
    echo ""
    print_manual_steps
    ;;

  finish)
    if [[ ! -f "${ACTIVE_FILE}" ]]; then
      echo "ERROR: No active A/B test. Start one with --start test0..test4." >&2
      exit 1
    fi
    TEST_ID="$(python3 -c "import json; print(json.load(open('${ACTIVE_FILE}'))['test_id'])")"
    START_TS="$(python3 -c "import json; print(json.load(open('${ACTIVE_FILE}'))['start_ts'])")"
    mkdir -p "${LOG_DIR}"
    OUT="${LOG_DIR}/phase19a3-ab-${TEST_ID}-$(date +%Y%m%d-%H%M%S).txt"

    echo "=== Capturing fresh journal errors since ${START_TS} (${TEST_ID}) ==="
    /home/mahdi/Ubuntu-Setup/scripts/19-rendering-diagnostics.sh --since "${START_TS}" | tee "${OUT}"
    echo ""
    echo "=== Restoring Original Configuration ==="
    restore_state
    echo "A/B test ${TEST_ID} report saved: ${OUT}"
    ;;

  restore)
    restore_state
    ;;
esac
