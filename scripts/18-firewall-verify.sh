#!/usr/bin/env bash
# HellsKitchen OS — Phase 18B: Read-Only UFW Firewall Verification
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Config File Checks ==="
grep -qx 'ENABLED=yes' /etc/ufw/ufw.conf 2>/dev/null \
  && ok "ufw.conf: ENABLED=yes" \
  || warn "ufw.conf: ENABLED is not 'yes' (firewall still disabled)"
grep -qx 'LOGLEVEL=low' /etc/ufw/ufw.conf 2>/dev/null \
  && ok "ufw.conf: LOGLEVEL=low" \
  || warn "ufw.conf: LOGLEVEL != low"

echo ""
echo "=== 2. Live UFW Status (requires root/sudo) ==="
if [[ "${EUID}" -eq 0 ]]; then
  STATUS="$(ufw status verbose)"
  echo "${STATUS}"
  echo "${STATUS}" | grep -q '^Status: active' && ok "UFW is active" || bad "UFW is NOT active"
  echo "${STATUS}" | grep -q 'deny (incoming)' && ok "Default incoming = deny" || bad "Default incoming != deny"
  echo "${STATUS}" | grep -q 'allow (outgoing)' && ok "Default outgoing = allow" || bad "Default outgoing != allow"
  echo "${STATUS}" | grep -q 'Logging: on (low)' && ok "Logging = low" || warn "Check logging level"
else
  warn "Run with 'sudo $0' to verify live netfilter/UFW status and rules."
fi

echo ""
echo "=== 3. Non-Privileged Socket Reminder ==="
echo "LocalSend note: No port 53317 rule was opened automatically."
echo "Test LocalSend discovery & transfer after enabling UFW (see docs/PHASE_18B_HARDENING.md)."

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
