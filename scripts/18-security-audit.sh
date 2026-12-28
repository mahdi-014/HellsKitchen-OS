#!/usr/bin/env bash
# HellsKitchen OS — Phase 18: Defensive Read-Only Security & Privacy Audit
# - ZERO system modifications, ZERO installs/removals, ZERO remote scans.
# - ZERO automatic sudo. Redacts usernames, IPs, hardware IDs, emails & secrets.
# - Never reads private keys, cookies, browser profiles, tokens, or shell history.
set -uo pipefail

echo "================================================================"
echo "HellsKitchen OS — Phase 18 Read-Only Security Audit (Redacted)"
echo "Date: $(date -Is)"
echo "================================================================"

echo ""
echo "=== 1. Kernel, Reboot & Automatic Updates ==="
echo "Kernel          : $(uname -r)"
echo "Kernel taint    : $(cat /proc/sys/kernel/tainted 2>/dev/null || echo 'unverified')"
[[ -f /var/run/reboot-required ]] && echo "Reboot required : YES" || echo "Reboot required : NO"
echo "Unattended cfg  :"
grep -E 'APT::Periodic::(Update-Package-Lists|Unattended-Upgrade)' /etc/apt/apt.conf.d/20auto-upgrades 2>/dev/null || echo "  unverified"
echo "Local APT sim   : $(apt-get -s upgrade 2>/dev/null | grep -E '^[0-9]+ upgraded' || echo 'unverified')"

echo ""
echo "=== 2. CPU Security Mitigations & Microcode ==="
echo "Active microcode: $(grep -m1 'microcode' /proc/cpuinfo | awk '{print $3}')"
echo "intel-microcode : $(dpkg-query -W -f='${Version}' intel-microcode 2>/dev/null || echo 'missing') (candidate: $(apt-cache policy intel-microcode 2>/dev/null | awk '/Candidate:/ {print $2}'))"
for f in gather_data_sampling mmio_stale_data spectre_v1 spectre_v2 srbds retbleed spec_store_bypass meltdown; do
  [[ -r "/sys/devices/system/cpu/vulnerabilities/${f}" ]] && echo "  ${f}: $(cat "/sys/devices/system/cpu/vulnerabilities/${f}")"
done

echo ""
echo "=== 3. Firewall Configuration (Unprivileged Read) ==="
if [[ -r /etc/ufw/ufw.conf ]]; then
  grep -E '^(ENABLED|LOGLEVEL)=' /etc/ufw/ufw.conf
else
  echo "ufw.conf: unverified"
fi
echo "Live UFW/nftables rules: [UNVERIFIED without sudo — see privileged section below]"

echo ""
echo "=== 4. AppArmor & APT Repository Signatures ==="
echo "apparmor pkg    : $(dpkg-query -W -f='${Version}' apparmor 2>/dev/null || echo 'missing')"
[[ -x /usr/sbin/aa-status ]] && echo "aa-status bin   : present (live status requires sudo)" || echo "aa-status bin   : missing"
echo "APT sources     :"
for f in /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
  [[ -f "$f" ]] || continue
  echo "  - $(basename "$f"):"
  grep -iE '^(deb|URIs:|Signed-By:|Types:|Suites:)' "$f" 2>/dev/null | sed -E 's/(signed-by=[^] ]+).*/\1]/i; s/^/      /'
done

echo ""
echo "=== 5. Autostart & Manual User-Level Binaries ==="
echo "User autostart  : $(ls -1 "${HOME}/.config/autostart" 2>/dev/null | tr '\n' ' ' || echo 'none')"
echo "System autostart: $(ls -1 /etc/xdg/autostart/ 2>/dev/null | wc -l) entries"
for bin in \
  "${HOME}/.local/opt/telegram/Telegram" \
  "${HOME}/.local/bin/obscura" \
  "/opt/Antigravity/antigravity-app"; do
  [[ -x "${bin}" ]] && echo "  [PRESENT] ${bin/#$HOME/'~'}" || echo "  [ABSENT]  ${bin/#$HOME/'~'}"
done
[[ -d "${HOME}/.local/opt/antigravity-ide" ]] && echo "  [PRESENT] ~/.local/opt/antigravity-ide/" || echo "  [ABSENT]  ~/.local/opt/antigravity-ide/"

echo ""
echo "=== 6. Developer Security Hygiene (NO secrets/keys/history printed!) ==="
if [[ -d "${HOME}/.ssh" ]]; then
  echo "~/.ssh mode     : $(stat -c '%a' "${HOME}/.ssh")"
  find "${HOME}/.ssh" -maxdepth 1 -type f ! -name '*.pub' -printf '  private-file mode=%m name=%f\n' 2>/dev/null | sed -E 's/name=.*/name=[REDACTED-KEY]/'
  find "${HOME}/.ssh" -maxdepth 1 -type f -name '*.pub' -printf '  public-file  mode=%m\n' 2>/dev/null
else
  echo "~/.ssh          : absent or not mounted"
fi
git config --global --get credential.helper >/dev/null 2>&1 \
  && echo "git cred helper : configured (value redacted)" || echo "git cred helper : unset"
if command -v gh >/dev/null 2>&1; then
  echo "gh CLI          : installed (check auth locally with 'gh auth status' — not dumped here)"
fi
echo "Zsh hist flags  : $(grep -E 'setopt (HIST_IGNORE_SPACE|HIST_IGNORE_ALL_DUPS)' /home/mahdi/Ubuntu-Setup/configs/zsh/hellskitchen.zsh 2>/dev/null | tr '\n' '; ')"

echo ""
echo "=== 7. Listening Sockets (Non-Privileged View, IPs Redacted) ==="
if command -v ss >/dev/null 2>&1; then
  ss -tuln 2>/dev/null | awk 'NR==1{print; next} {gsub(/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/, "[IPV4]"); gsub(/\[[0-9a-fA-F:]+\]/, "[IPV6]"); print}' || echo "ss unavailable"
fi

echo ""
echo "=== 8. Backup & Snapshot Inventory ==="
echo "Workspace backups: $(ls -1 /home/mahdi/Ubuntu-Setup/backups/ 2>/dev/null | wc -l) entries"
[[ -f /etc/timeshift/timeshift.json ]] && echo "timeshift.json   : present" || echo "timeshift.json   : not visible"
echo "Timeshift list   : [UNVERIFIED without sudo]"

echo ""
echo "=== 9. Optional Privileged Read-Only Checks (Run Manually if Desired) ==="
cat <<'EOF'
Why sudo is needed for these 4 read-only checks:
  1. sudo ufw status verbose     # Live netfilter/UFW firewall policy & rules
  2. sudo /usr/sbin/aa-status    # Active AppArmor profiles in enforce/complain mode
  3. sudo ss -tulpn              # Process names owning each listening socket
  4. sudo timeshift --list       # Verify RSYNC snapshots on /dev/sda2
EOF
