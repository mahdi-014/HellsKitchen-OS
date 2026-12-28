# Security Recommendations — HellsKitchen OS *(No Changes Applied Yet)*

Prioritized, minimal-friction hardening plan — **awaiting explicit user review & approval.**

## 1. High Priority — Enable Minimal Workstation Firewall *(Recommended First)*
```bash
# Default safe laptop policy (run ONLY after your approval):
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
sudo ufw status verbose
```
**Optional LocalSend rule (ONLY on trusted home Wi-Fi, NOT public Wi-Fi):**
```bash
# Replace 192.168.1.0/24 with your real home subnet:
sudo ufw allow from 192.168.1.0/24 to any port 53317 proto tcp
sudo ufw allow from 192.168.1.0/24 to any port 53317 proto udp
```
*Rollback:* `sudo ufw disable` (or `sudo ufw delete allow ...`).

## 2. Verify Live Host State (Read-Only)
- Confirm **`sudo /usr/sbin/aa-status`** shows standard Ubuntu AppArmor profiles enforcing.
- Confirm **`sudo ss -tulpn`** shows zero unexpected `0.0.0.0` / `::` listeners.
- Confirm **`stat -c '%a' ~/.ssh`** is **`700`** (if not: `chmod 700 ~/.ssh` and `chmod 600 ~/.ssh/id_*` excluding `.pub`).
- Confirm **`sudo timeshift --list`** still lists snapshot `2026-12-26_22-07-48` (`HellsKitchen-Pre-Customization`).

## 3. Keep As-Is (Do NOT Change Blindly)
- **CPU `GDS` / `MMIO`:** Keep `intel-microcode` updated via `unattended-upgrades`; do **not** disable SMT or force AVX off unless running untrusted multi-tenant workloads.
- **Secure Boot:** Keep untouched until a Live USB recovery stick is ready.
- **Dev servers:** Always bind local dev servers to **`127.0.0.1`**, never `0.0.0.0`.
- **Antigravity:** Preserve **Request Review** mode so every privileged/destructive command requires your explicit approval.
- **Clipboard Indicator:** Marked **Deferred** (skipped intentionally in Phase 15).
