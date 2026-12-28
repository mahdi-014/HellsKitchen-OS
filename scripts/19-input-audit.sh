#!/usr/bin/env bash
# HellsKitchen OS — Phase 19D Read-Only Touchpad, Mouse & Gesture Audit
# Zero sudo. Zero packages installed. Zero keystroke or raw input capture.
# Saves report under /home/mahdi/Ubuntu-Setup/logs/.
set -uo pipefail

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
LOG_DIR="${REPO_ROOT}/logs"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase19d-input-audit-${STAMP}.txt"
mkdir -p "${LOG_DIR}"

{
  echo "============================================================"
  echo "HellsKitchen OS — Phase 19D Input & Touchpad Audit (${STAMP})"
  echo "============================================================"
  echo "SESSION_TYPE: ${XDG_SESSION_TYPE:-unset}"
  echo "DBUS_SESSION: $([[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && echo 'present' || echo 'UNSET (live GSettings show defaults)')"

  echo ""
  echo "=== 1. Diagnostic Tools Present (No Auto-Install) ==="
  for t in libinput udevadm lsusb evtest; do
    printf "  %-10s : %s\n" "${t}" "$(command -v "${t}" 2>/dev/null || echo 'not installed')"
  done

  echo ""
  echo "=== 2. Detected Pointing Devices & Hardware Capabilities ==="
  python3 - <<'PY'
import re

def decode_words(hex_str):
    words = [int(w, 16) for w in hex_str.split()]
    words.reverse()
    return {i * 64 + b for i, w in enumerate(words) for b in range(64) if (w >> b) & 1}

prop_map = {0: "POINTER", 2: "BUTTONPAD", 4: "SEMI_MT"}
key_map = {
    272: "BTN_LEFT", 273: "BTN_RIGHT", 274: "BTN_MIDDLE",
    325: "BTN_TOOL_FINGER", 328: "BTN_TOOL_QUINTTAP",
    330: "BTN_TOUCH", 333: "BTN_TOOL_DOUBLETAP",
    334: "BTN_TOOL_TRIPLETAP", 335: "BTN_TOOL_QUADTAP",
}
abs_map = {
    0: "ABS_X", 1: "ABS_Y", 47: "ABS_MT_SLOT",
    48: "ABS_MT_TOUCH_MAJOR", 53: "ABS_MT_POSITION_X",
    54: "ABS_MT_POSITION_Y", 55: "ABS_MT_TOOL_TYPE",
    57: "ABS_MT_TRACKING_ID", 58: "ABS_MT_PRESSURE",
}

blocks = open("/proc/bus/input/devices", encoding="utf-8", errors="replace").read().strip().split("\n\n")
found = 0
for blk in blocks:
    if not re.search(r"Touchpad|TouchPad|Mouse|SYN|ELAN|ALPS|FTCS", blk, re.I):
        continue
    found += 1
    info = {}
    for line in blk.splitlines():
        if line.startswith(("I:", "N:", "H:", "B: PROP=", "B: KEY=", "B: ABS=")):
            if line.startswith("B: "):
                k, v = line[3:].split("=", 1)
                info[k] = v
            else:
                info[line[0]] = line[3:]
    print(f"  Device #{found}: {info.get('N', '?')}")
    print(f"    Info     : {info.get('I', '?')}")
    print(f"    Handlers : {info.get('H', '?')}")
    if "PROP" in info:
        ps = [prop_map.get(b, f"bit{b}") for b in sorted(decode_words(info["PROP"]))]
        if ps: print(f"    Props    : {', '.join(ps)}")
    if "KEY" in info and re.search(r"Touchpad|TouchPad|FTCS", info.get("N", ""), re.I):
        ks = decode_words(info["KEY"])
        knames = [key_map[b] for b in sorted(ks) if b in key_map]
        max_f = 5 if 328 in ks else 4 if 335 in ks else 3 if 334 in ks else 2 if 333 in ks else 1
        print(f"    MT Keys  : {', '.join(knames)} (up to {max_f}-finger hardware support)")
    if "ABS" in info and re.search(r"Touchpad|TouchPad|FTCS", info.get("N", ""), re.I):
        ab = decode_words(info["ABS"])
        anames = [abs_map[b] for b in sorted(ab) if b in abs_map]
        has_pressure = (48 in ab or 58 in ab)
        print(f"    MT Axes  : {', '.join(anames)}")
        print(f"    Palm Note: {'hardware pressure/size axes present' if has_pressure else 'no ABS_MT_PRESSURE/TOUCH_MAJOR — relies on disable-while-typing + libinput heuristics'}")
PY

  echo ""
  echo "=== 3. Active Touchpad Kernel Driver (Read-Only Sysfs) ==="
  for d in /sys/bus/hid/devices/*2808:0101* /sys/bus/i2c/devices/*FTCS*; do
    [[ -e "${d}" ]] || continue
    echo "  $(basename "${d}") -> driver: $(basename "$(readlink -f "${d}/driver" 2>/dev/null)" 2>/dev/null || echo 'none')"
  done

  echo ""
  echo "=== 4. Touchpad GSettings (org.gnome.desktop.peripherals.touchpad) ==="
  for k in tap-to-click tap-and-drag tap-and-drag-lock natural-scroll \
           two-finger-scrolling-enabled edge-scrolling-enabled \
           disable-while-typing click-method speed accel-profile \
           middle-click-emulation send-events; do
    if gsettings list-keys org.gnome.desktop.peripherals.touchpad 2>/dev/null | grep -qx "${k}"; then
      printf "  %-30s = %-16s | %s\n" "${k}" \
        "$(gsettings get org.gnome.desktop.peripherals.touchpad "${k}" 2>/dev/null)" \
        "$(gsettings range org.gnome.desktop.peripherals.touchpad "${k}" 2>/dev/null | tr '\n' ' ')"
    else
      printf "  %-30s = UNSUPPORTED\n" "${k}"
    fi
  done

  echo ""
  echo "=== 5. External Mouse GSettings (Read-Only — NEVER Modified by Phase 19D) ==="
  gsettings list-recursively org.gnome.desktop.peripherals.mouse 2>/dev/null | sed 's/^/  /'

  echo ""
  echo "=== 6. Gesture Extension Check (Zero Extra Daemons Policy) ==="
  for bad in touchegg fusuma libinput-gestures; do
    printf "  %-20s : %s\n" "${bad}" "$(command -v "${bad}" >/dev/null 2>&1 && echo 'present' || echo 'absent (clean)')"
  done

  echo ""
  echo "Saved report: ${OUT}"
  echo "Zero settings modified. Zero raw input or keystrokes recorded."
} | tee "${OUT}"
