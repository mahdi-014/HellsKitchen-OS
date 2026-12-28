#!/usr/bin/env bash
# HellsKitchen OS — Read-Only Wi-Fi Speed Diagnostic (Zero Changes, Zero sudo)
# Redacts exact IP/BSSID/SSID if needed? Prints link metrics only (no Wi-Fi password!).
set -uo pipefail

echo "============================================================"
echo "HellsKitchen OS — Live Wi-Fi Diagnostics (Read-Only)"
echo "============================================================"

IFACE="$(iw dev 2>/dev/null | awk '$1=="Interface"{print $2; exit}')"
echo "Interface : ${IFACE:-not found}"
echo "PowerProf : $(powerprofilesctl get 2>/dev/null || echo 'N/A')"
echo "BT state  : $(bluetoothctl show 2>/dev/null | awk '/Powered:/{print $2}' || echo 'N/A')"
echo ""

echo "=== 1. Active Wi-Fi Link (Band, Freq, Signal, Rx/Tx Bitrate) ==="
if [[ -n "${IFACE}" ]]; then
  iw dev "${IFACE}" link 2>&1 | sed -E 's/(Connected to )[0-9a-f:]+/\1[REDACTED-BSSID]/I; s/(SSID: ).*/\1[REDACTED-SSID]/'
  echo ""
  echo "=== 2. Power Save & Channel Info ==="
  iw dev "${IFACE}" get power_save 2>&1
  iw dev "${IFACE}" info 2>&1 | grep -E "type|channel|width|txpower"
  echo ""
  echo "=== 3. NetworkManager Device Summary (No Passwords) ==="
  nmcli -f DEVICE,TYPE,STATE,CHAN,RATE,SIGNAL,BARS dev wifi list ifname "${IFACE}" 2>/dev/null | head -n 10 || true
  echo ""
  echo "=== 4. IP / MTU / DNS ==="
  ip -br addr show "${IFACE}" 2>&1 | awk '{print $1, $2}'
  echo "MTU: $(cat "/sys/class/net/${IFACE}/mtu" 2>/dev/null || echo '?')"
  resolvectl status "${IFACE}" 2>/dev/null | grep -E "DNS Servers|Current DNS" || true
fi

echo ""
echo "=== 5. Regulatory Domain ==="
iw reg get 2>&1 | head -n 22

echo ""
echo "=== 6. Power-Save Config & Driver Params ==="
cat /etc/NetworkManager/conf.d/default-wifi-powersave-on.conf 2>/dev/null || echo "no default-wifi-powersave-on.conf"
echo "iwlwifi.power_save  = $(cat /sys/module/iwlwifi/parameters/power_save 2>/dev/null || echo '?')"
echo "iwlmvm.power_scheme = $(cat /sys/module/iwlmvm/parameters/power_scheme 2>/dev/null || echo '?')"
echo "iwlwifi.bt_coex     = $(cat /sys/module/iwlwifi/parameters/bt_coex_active 2>/dev/null || echo '?')"

echo ""
echo "=== 7. Recent iwlwifi Firmware / Errors (current boot, max 15) ==="
journalctl -b --no-pager 2>/dev/null | grep -iE "iwlwifi|wlp0s20f3" | grep -iE "error|fail|warn|loaded firmware|microcode|deauth|disassoc" | tail -n 15 || echo "(requires sudo/journal access)"

echo ""
echo "ZERO changes made. Share this output to build the exact targeted fix."
