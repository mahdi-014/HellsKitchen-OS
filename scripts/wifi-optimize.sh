#!/usr/bin/env bash
# HellsKitchen OS — Minimal Wi-Fi Max-Throughput Fix (Intel Wireless-AC 9462 / iwlwifi)
# Creates ONLY 2 reversible drop-in configs (never edits Ubuntu factory files!):
#   1. /etc/NetworkManager/conf.d/99-hellskitchen-wifi-powersave-off.conf (wifi.powersave = 2)
#   2. /etc/modprobe.d/99-hellskitchen-iwlmvm-active.conf (options iwlmvm power_scheme=1)
# Plus switches live interface power_save off immediately.
#
# Does NOT touch DNS, Bluetooth, regulatory domain, UFW, audio, or desktop settings.
# Usage:
#   ./scripts/wifi-optimize.sh [--dry-run]   # read-only preview (default)
#   ./scripts/wifi-optimize.sh --apply       # interactive YES + sudo for 2 drop-in files
#   ./scripts/wifi-optimize.sh --verify      # read-only check
#   ./scripts/wifi-optimize.sh --rollback    # remove both drop-in files & restore default
set -euo pipefail

MODE="dry-run"
case "${1:-}" in
  --apply)    MODE="apply" ;;
  --verify)   MODE="verify" ;;
  --rollback) MODE="rollback" ;;
  --dry-run|"") MODE="dry-run" ;;
  -h|--help)  sed -n '2,12p' "$0"; exit 0 ;;
  *) echo "Unknown option: $1" >&2; exit 1 ;;
esac

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Run as your NORMAL user (NOT root/sudo directly); sudo is invoked only when needed." >&2
  exit 1
fi

NM_FILE="/etc/NetworkManager/conf.d/99-hellskitchen-wifi-powersave-off.conf"
MP_FILE="/etc/modprobe.d/99-hellskitchen-iwlmvm-active.conf"
IFACE="$(iw dev 2>/dev/null | awk '$1=="Interface"{print $2; exit}' || true)"

show_verify() {
  echo "=== Wi-Fi Power-Save Verification (Read-Only) ==="
  echo "  Interface           : ${IFACE:-not found}"
  if [[ -n "${IFACE}" ]]; then
    echo "  Live power_save     : $(iw dev "${IFACE}" get power_save 2>&1)"
    iw dev "${IFACE}" link 2>&1 | grep -E "freq:|signal:|rx bitrate:|tx bitrate:" | sed 's/^/  /' || true
  fi
  echo "  NM override file    : $([[ -f "${NM_FILE}" ]] && echo "PRESENT ($(cat "${NM_FILE}" | tr '\n' ' '))" || echo 'absent')"
  echo "  modprobe override   : $([[ -f "${MP_FILE}" ]] && echo "PRESENT ($(cat "${MP_FILE}"))" || echo 'absent')"
  echo "  iwlmvm.power_scheme : $(cat /sys/module/iwlmvm/parameters/power_scheme 2>/dev/null || echo '?') (1=active after reboot, 2=balanced)"
}

case "${MODE}" in
  dry-run)
    echo "[DRY-RUN] Zero changes made. Target interface: ${IFACE:-<auto>}"
    echo "  1. Live toggle : sudo iw dev ${IFACE:-wlp0s20f3} set power_save off"
    echo "  2. Create      : ${NM_FILE}"
    printf '       [connection]\n       wifi.powersave = 2\n'
    echo "  3. Create      : ${MP_FILE}"
    echo "       options iwlmvm power_scheme=1"
    echo "  4. Reload      : sudo systemctl reload NetworkManager"
    echo ""
    echo "Battery tradeoff: ~0.1-0.3 W extra while on Wi-Fi. Undo anytime with --rollback."
    ;;

  apply)
    echo "=== Planned Wi-Fi Optimization ==="
    echo "  Interface: ${IFACE:-wlp0s20f3}"
    echo "  1. ${NM_FILE}  -> wifi.powersave = 2 (off)"
    echo "  2. ${MP_FILE}  -> options iwlmvm power_scheme=1 (active; effective next reboot)"
    echo "  3. Immediate live 'iw dev ... set power_save off' + reload NetworkManager"
    echo "  Untouched: DNS, Bluetooth, regulatory domain, UFW, audio, desktop."
    read -r -p "Type YES to apply: " CONFIRM
    [[ "${CONFIRM}" == "YES" ]] || { echo "Aborted."; exit 1; }

    sudo tee "${NM_FILE}" >/dev/null <<'EOF'
# HellsKitchen OS — Disable Wi-Fi power saving for max sustained throughput (2 = disable)
[connection]
wifi.powersave = 2
EOF
    sudo chmod 644 "${NM_FILE}"

    sudo tee "${MP_FILE}" >/dev/null <<'EOF'
# HellsKitchen OS — Keep Intel iwlmvm radio in active (max throughput) mode (1 = active, 2 = balanced)
options iwlmvm power_scheme=1
EOF
    sudo chmod 644 "${MP_FILE}"

    if [[ -n "${IFACE}" ]]; then
      sudo iw dev "${IFACE}" set power_save off
    fi
    sudo systemctl reload NetworkManager
    echo ""
    echo "[APPLIED] Live Wi-Fi power save turned OFF immediately!"
    echo "Note: Reboot once when convenient so 'iwlmvm.power_scheme' switches from 2 -> 1."
    echo ""
    show_verify
    ;;

  verify)
    show_verify
    ;;

  rollback)
    read -r -p "Type YES to remove Wi-Fi power-save overrides & restore Ubuntu default: " CONFIRM
    [[ "${CONFIRM}" == "YES" ]] || { echo "Aborted."; exit 1; }
    sudo rm -f "${NM_FILE}" "${MP_FILE}"
    [[ -n "${IFACE}" ]] && sudo iw dev "${IFACE}" set power_save on || true
    sudo systemctl reload NetworkManager
    echo "[ROLLED BACK] Ubuntu defaults restored (reboot to revert iwlmvm.power_scheme to 2)."
    show_verify
    ;;
esac
