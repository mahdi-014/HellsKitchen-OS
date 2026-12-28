# Phase 18B — Minimal Security Hardening

**Date:** 2026-12-27 (+06:00)  
**Mode:** Read-only prep + opt-in `--apply` firewall script (zero privileged modifications executed inside sandbox).

---

## 1. UDP Port `3702` Python3 Process — Identified ✅
- **Package:** **`wsdd 2:0.8-5ubuntu1`** (*Python Web Services Discovery Daemon*)
- **Reverse Dependencies:** Direct Ubuntu dependency of **`ubuntu-desktop-minimal`** and **`gvfs-backends`**.
- **Purpose:** Legitimate LAN Windows/SMB network discovery (`WS-Discovery` multicast on UDP `3702`) for Nautilus *Other Locations*.
- **Verdict:** ✅ **Legitimate system service** — do **not** terminate or uninstall. Once UFW is enabled (`default deny incoming`), unsolicited inbound discovery traffic from untrusted public Wi-Fi is automatically blocked.
- *Optional host confirmation (read-only, no secrets printed):* `ps -eo pid,comm,unit | grep -i wsdd` or `sudo ss -tulpn | grep 3702`.

---

## 2. Intel GDS (`CVE-2022-40982` / Downfall) Investigation
- **CPU:** Intel Core `i7-10510U` (`GenuineIntel`, Family `6`, Model `142`/`0x8e`, Stepping `12`/`0x0c` → signature **`06-8e-0c`**)
- **Kernel:** `7.0.0-56-generic` — **zero `mitigations=off` or `gather_data_sampling=off` flags** in `/proc/cmdline`
- **Active Microcode:** **`0x100`** (`intel-microcode 3.20260210.1ubuntu2` = latest cached APT candidate)
- **Diagnosis:** The `Vulnerable` status is **NOT** caused by a disabled kernel mitigation flag — it reflects the active CPU microcode revision / hardware `GDS_CTRL` support on Comet Lake `06-8e-0c` as delivered by current firmware/microcode packages.
- **Evidence-Based Recommendation:**
  - **Keep `unattended-upgrades` enabled** so any newer Intel microcode update installs automatically.
  - **Do NOT add `gather_data_sampling=force`** (disables/traps AVX instructions, heavy performance loss across media, crypto, Python/NumPy, builds).
  - **Do NOT disable SMT/Hyper-Threading** on this 4C/8T personal laptop.
  - *Check early microcode load log on host:* `sudo dmesg | grep -iE 'microcode|gather|gds'`
- **Official Refs:** Intel SA-00828 (`CVE-2022-40982`), Linux `admin-guide/hw-vuln/gather_data_sampling.rst`.

---

## 3. Minimal UFW Firewall Hardening Plan

**Verified Pre-Flight Baseline:**
- Conflicting managers: **None** (`firewalld`/`shorewall`/`ferm` absent; `nftables.service` inactive)
- `/etc/ufw/ufw.conf`: `ENABLED=no`, `LOGLEVEL=low`
- `/etc/default/ufw`: `IPV6=yes`, `DEFAULT_INPUT_POLICY="DROP"`, `DEFAULT_OUTPUT_POLICY="ACCEPT"`, `DEFAULT_FORWARD_POLICY="DROP"` *(routed policy preserved!)*
- Local session: No active `SSH_CONNECTION`/`SSH_TTY`, no active VPN/tunnel interfaces.

**Created Scripts (`scripts/`, all `bash -n` OK & dry-run tested):**
- [18-firewall.sh](file:///home/mahdi/Ubuntu-Setup/scripts/18-firewall.sh) — Read-only by default; requires explicit **`--apply`** + typing **`YES`**; aborts if any custom `ufw show added` rules exist; saves private backup to `/root/hellskitchen-ufw-backup-<TS>/` (`700/600`); sets `deny incoming`, `allow outgoing`, `logging low`; preserves routed policy; **never uses `--force` or `ufw reset`**, **opens zero ports**.
- [18-firewall-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/18-firewall-verify.sh) — Verifies config + live `ufw status verbose`.
- [18-firewall-rollback.sh](file:///home/mahdi/Ubuntu-Setup/scripts/18-firewall-rollback.sh) — Restores recorded original policies, logging, and enabled/disabled state without deleting unrelated rules.
- [18-cpu-security-check.sh](file:///home/mahdi/Ubuntu-Setup/scripts/18-cpu-security-check.sh) — Read-only CPU GDS & microcode check.

---

## 4. Exact Host Terminal Commands

```bash
# 1. Read-only pre-check (NO changes)
/home/mahdi/Ubuntu-Setup/scripts/18-firewall.sh
/home/mahdi/Ubuntu-Setup/scripts/18-cpu-security-check.sh
sudo ufw show added

# 2. Optional confirm wsdd owns UDP 3702 & inspect early microcode boot log (read-only)
sudo ss -tulpn | grep 3702
sudo dmesg | grep -iE 'microcode|gather|gds'

# 3. Apply minimal UFW hardening (interactive confirmation required — NO --force, NO reset)
sudo /home/mahdi/Ubuntu-Setup/scripts/18-firewall.sh --apply

# 4. Verify live firewall state
sudo /home/mahdi/Ubuntu-Setup/scripts/18-firewall-verify.sh
```

**Rollback (anytime):**
```bash
sudo /home/mahdi/Ubuntu-Setup/scripts/18-firewall-rollback.sh
```

---

## 5. LocalSend Compatibility After Enabling UFW *(Optional — NOT Applied)*

1. First **test** LocalSend on your home Wi-Fi with UFW enabled (`default deny incoming`). Discovery/incoming transfers will likely be blocked while outgoing transfers may fail handshake.
2. **ONLY on a trusted home network** (never on public/campus Wi-Fi, never globally!), open port `53317` scoped strictly to your LAN subnet (find subnet via `ip -brief addr`):
   ```bash
   # Replace 192.168.1.0/24 with your actual trusted home subnet!
   sudo ufw allow from 192.168.1.0/24 to any port 53317 proto tcp comment 'LocalSend trusted LAN TCP'
   sudo ufw allow from 192.168.1.0/24 to any port 53317 proto udp comment 'LocalSend trusted LAN UDP'
   ```
3. To remove those rules later:
   ```bash
   sudo ufw status numbered
   sudo ufw delete <rule-number>
   ```

*Stopped cleanly before performance optimization. Phase 13 and Clipboard Indicator remain deferred; all apps, audio, desktop, terminal, Git, and shortcuts preserved untouched.*
