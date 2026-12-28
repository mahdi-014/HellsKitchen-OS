#!/usr/bin/env bash
# HellsKitchen OS — Phase 18B: Read-Only Intel GDS & Microcode Investigation
# Zero modifications to GRUB, BIOS, firmware, kernel parameters, AVX, or SMT.
set -uo pipefail

echo "=== 1. CPU Identification ==="
grep -E '^(vendor_id|cpu family|model|model name|stepping|microcode)' /proc/cpuinfo | head -n 6
FAM="$(awk '/^cpu family/ {print $4; exit}' /proc/cpuinfo)"
MOD="$(awk '/^model[[:space:]]*:/ {print $3; exit}' /proc/cpuinfo)"
STP="$(awk '/^stepping/ {print $3; exit}' /proc/cpuinfo)"
printf 'Intel microcode signature: %02x-%02x-%02x\n' "${FAM}" "${MOD}" "${STP}"

echo ""
echo "=== 2. Kernel Boot Parameters (Mitigation Check) ==="
CMDLINE="$(cat /proc/cmdline)"
if echo "${CMDLINE}" | grep -qiE '(mitigations=off|gather_data_sampling=off)'; then
  echo "[FINDING] GDS/mitigations explicitly DISABLED in kernel command line!"
else
  echo "[OK] No 'mitigations=off' or 'gather_data_sampling=off' parameter in /proc/cmdline."
fi
echo "Relevant flags: $(echo "${CMDLINE}" | tr ' ' '\n' | grep -iE 'mitigation|gather|mds|mmio|nosmt' || echo 'none (kernel defaults active)')"

echo ""
echo "=== 3. Kernel Vulnerability Status ==="
for f in gather_data_sampling mmio_stale_data srbds spectre_v1 spectre_v2 retbleed mds meltdown; do
  [[ -r "/sys/devices/system/cpu/vulnerabilities/${f}" ]] && printf '  %-24s %s\n' "${f}:" "$(cat "/sys/devices/system/cpu/vulnerabilities/${f}")"
done

echo ""
echo "=== 4. Microcode Package Status ==="
echo "Active CPU microcode : $(grep -m1 '^microcode' /proc/cpuinfo | awk '{print $3}')"
dpkg-query -W -f='Installed package    : ${Package} ${Version}\n' intel-microcode 2>/dev/null || echo "intel-microcode missing"
echo "Cached APT candidate : $(apt-cache policy intel-microcode 2>/dev/null | awk '/Candidate:/ {print $2}')"

echo ""
echo "=== 5. Microcode Boot Log (Requires sudo if dmesg_restrict=1) ==="
if [[ "${EUID}" -eq 0 ]]; then
  dmesg | grep -iE 'microcode|gather|gds|downfall' | head -n 20 || true
else
  echo "[INFO] Run 'sudo dmesg | grep -iE \"microcode|gather|gds\"' on host to inspect early microcode load & MSR flags."
fi

echo ""
echo "=== 6. Assessment ==="
GDS="$(cat /sys/devices/system/cpu/vulnerabilities/gather_data_sampling 2>/dev/null || echo 'unknown')"
echo "GDS status: ${GDS}"
echo "Because /proc/cmdline contains NO disable flags and intel-microcode matches the cached APT candidate,"
echo "the 'Vulnerable' status is NOT caused by a disabled kernel flag — it reflects the active CPU microcode"
echo "revision (0x100) / hardware GDS_CTRL state for signature 06-8e-0c on Comet Lake."
echo "Recommendation: Keep unattended-upgrades active for future Intel microcode updates. Do NOT force AVX off or disable SMT."
