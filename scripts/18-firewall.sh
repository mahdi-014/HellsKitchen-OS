#!/usr/bin/env bash
# HellsKitchen OS — Phase 18B: Minimal UFW Workstation Firewall
# - READ-ONLY BY DEFAULT (zero changes without explicit --apply).
# - NEVER uses --force, NEVER runs ufw reset, NEVER opens any ports automatically.
# - Backs up /etc/ufw & /etc/default/ufw privately (mode 700/600) before applying.
# - Preserves routed/FORWARD policy, sets deny incoming, allow outgoing, logging low.
set -euo pipefail

APPLY=0
if [[ "${1:-}" == "--apply" ]]; then
  APPLY=1
elif [[ "${1:-}" != "" && "${1:-}" != "--dry-run" && "${1:-}" != "--check" ]]; then
  echo "Usage: $0 [--check|--dry-run|--apply]" >&2
  exit 1
fi

echo "=== 1. Pre-Flight Environment Checks (Read-Only) ==="
# Check conflicting firewall managers
CONFLICTS=()
for pkg in firewalld shorewall ferm; do
  if dpkg-query -W -f='${Status}\n' "${pkg}" 2>/dev/null | grep -q 'install ok installed'; then
    CONFLICTS+=("${pkg}")
  fi
done
if [[ "${#CONFLICTS[@]}" -gt 0 ]]; then
  echo "ERROR: Conflicting firewall manager package(s) detected: ${CONFLICTS[*]}" >&2
  exit 1
fi
echo "[OK] No conflicting firewall managers (firewalld/shorewall/ferm) installed."

# Check nftables standalone service
if command -v systemctl >/dev/null 2>&1; then
  NFT_STATE="$(systemctl is-active nftables.service 2>/dev/null || echo 'inactive')"
  echo "INFO: nftables.service state = ${NFT_STATE}"
  if [[ "${NFT_STATE}" == "active" ]]; then
    echo "WARN: Standalone nftables.service is active — review rules before enabling UFW." >&2
  fi
fi

# Detect remote SSH sessions
if [[ -n "${SSH_CONNECTION:-}" || -n "${SSH_TTY:-}" ]]; then
  echo "WARN: Active SSH session detected! Enabling UFW without allowing SSH could lock you out." >&2
  [[ "${APPLY}" -eq 1 ]] && { echo "STOPPING safely — review SSH rules manually first." >&2; exit 1; }
else
  echo "[OK] Local session (no active SSH_CONNECTION/SSH_TTY)."
fi

# Detect active VPN interfaces
VPNS="$(ip -o link show 2>/dev/null | awk -F': ' '{print $2}' | grep -E '^(tun|wg|ppp|tap)' || true)"
if [[ -n "${VPNS}" ]]; then
  echo "WARN: Active VPN/tunnel interface(s) detected: ${VPNS}"
else
  echo "[OK] No active VPN/tunnel interfaces detected."
fi

# Read unprivileged baseline config
echo ""
echo "=== 2. Current UFW Configuration ==="
grep -E '^(ENABLED|LOGLEVEL)=' /etc/ufw/ufw.conf 2>/dev/null || echo "ufw.conf: unreadable"
grep -E '^(IPV6|DEFAULT_INPUT_POLICY|DEFAULT_OUTPUT_POLICY|DEFAULT_FORWARD_POLICY)=' /etc/default/ufw 2>/dev/null || echo "/etc/default/ufw: unreadable"

if [[ "${APPLY}" -eq 0 ]]; then
  echo ""
  echo "=== READ-ONLY MODE (no changes made) ==="
  echo "To inspect live rules (read-only):"
  echo "  sudo ufw status verbose"
  echo "  sudo ufw show added"
  echo ""
  echo "To apply minimal policy (deny incoming, allow outgoing, keep routed, logging low):"
  echo "  sudo $0 --apply"
  exit 0
fi

# --- APPLY MODE REQUIRES ROOT + EXPLICIT INTERACTIVE CONFIRMATION ---
if [[ "${EUID}" -ne 0 ]]; then
  echo "ERROR: --apply requires root privileges: sudo $0 --apply" >&2
  exit 1
fi

echo ""
echo "=== 3. Live UFW Rule Inspection ==="
ufw status verbose
echo "--- ufw show added ---"
ADDED_RULES="$(ufw show added | tail -n +2 | grep -v '^\s*$' || true)"
if [[ -n "${ADDED_RULES}" ]]; then
  echo "${ADDED_RULES}"
  echo ""
  echo "STOPPING SAFELY: Existing custom UFW rules were found above."
  echo "Review them manually before proceeding (this script never resets or overwrites rules)."
  exit 1
fi
echo "(none — clean default rule set)"

echo ""
echo "=== 4. Proposed Changes (NO ports opened, NO reset, NO --force) ==="
echo "  - Backup /etc/ufw & /etc/default/ufw -> /root/hellskitchen-ufw-backup-<TS>/ (mode 700/600)"
echo "  - ufw default deny incoming"
echo "  - ufw default allow outgoing"
echo "  - Preserve routed/FORWARD policy untouched"
echo "  - ufw logging low"
echo "  - ufw enable (interactive confirmation)"
echo ""
read -r -p "Proceed with private backup and minimal UFW hardening? [type 'YES' to continue]: " confirm
if [[ "${confirm}" != "YES" ]]; then
  echo "Cancelled by user. Firewall untouched."
  exit 0
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="/root/hellskitchen-ufw-backup-${STAMP}"
umask 077
mkdir -p "${BACKUP_DIR}"
chmod 700 "${BACKUP_DIR}"
cp -a /etc/ufw "${BACKUP_DIR}/etc-ufw"
cp -a /etc/default/ufw "${BACKUP_DIR}/default-ufw"
{
  echo "ORIG_ENABLED=$(grep -E '^ENABLED=' /etc/ufw/ufw.conf | cut -d= -f2)"
  echo "ORIG_LOGLEVEL=$(grep -E '^LOGLEVEL=' /etc/ufw/ufw.conf | cut -d= -f2)"
  grep -E '^(DEFAULT_INPUT_POLICY|DEFAULT_OUTPUT_POLICY|DEFAULT_FORWARD_POLICY|IPV6)=' /etc/default/ufw
} > "${BACKUP_DIR}/state.env"
chmod 600 "${BACKUP_DIR}/state.env"
echo "${BACKUP_DIR}" > /root/hellskitchen-ufw-backup-latest.path
chmod 600 /root/hellskitchen-ufw-backup-latest.path
echo "[OK] Private backup saved: ${BACKUP_DIR}"

ufw default deny incoming
ufw default allow outgoing
ufw logging low
echo ""
echo "Enabling UFW (interactive — confirm if prompted):"
ufw enable

echo ""
echo "=== 5. Resulting Live Status Verification ==="
ufw status verbose
echo ""
echo "Rollback anytime with: sudo /home/mahdi/Ubuntu-Setup/scripts/18-firewall-rollback.sh"
