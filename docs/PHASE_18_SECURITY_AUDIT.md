# Phase 18 — Defensive Security & Privacy Audit Report

**Date:** 2026-12-27 (+06:00)  
**Mode:** Strictly read-only, non-privileged (zero installs, zero firewall/kernel/BIOS/service/audio changes, zero secrets read).  
**Redaction:** Usernames, hostnames, IPs, MACs, UUIDs, serials, emails, tokens, and private keys redacted.

---

## Executive Findings Matrix

| ID | Finding | Severity | Evidence | Status |
| :--- | :--- | :--- | :--- | :--- |
| **SEC-01** | **Host firewall (`UFW`) configured disabled** | **High** | `/etc/ufw/ufw.conf`: `ENABLED=no`, `LOGLEVEL=low` | Open (live rules Unverified) |
| **SEC-02** | **Secure Boot disabled (Platform in Setup Mode)** | **Medium** | Phase 01 `mokutil --sb-state`: `SecureBoot disabled`, `Platform is in Setup Mode` | Open (caution on 2021 INSYDE BIOS) |
| **SEC-03** | **CPU `gather_data_sampling` (CVE-2022-40982 / Downfall)** | **Medium** | `/sys/devices/system/cpu/vulnerabilities/gather_data_sampling`: `Vulnerable` (microcode `0x100`, `intel-microcode 3.20260210.1ubuntu2` latest local) | Open (hardware/microcode limitation) |
| **SEC-04** | **Manually updated standalone apps (no auto-update APT repo)** | **Low** | `obsidian`, `onlyoffice-desktopeditors`, `localsend` (standalone `.deb`); `antigravity-ide`, `telegram`, `obscura` (user-level extracted) | Policy documented |
| **SEC-05** | **Kernel & security packages up to date** | **Informational** | `7.0.0-56-generic` (`taint=0`), `reboot-required: NO`, `apt-get -s upgrade`: `0` pending, `unattended-upgrades` enabled | ✅ Healthy |
| **SEC-06** | **Signed HTTPS third-party APT repos** | **Informational** | `antigravity-app.list`, `brave-browser-release.sources`, `chatgpt.sources` all use dedicated keyrings + `signed-by` over HTTPS | ✅ Healthy |
| **SEC-07** | **Other CPU mitigations active** | **Informational** | Spectre v1/v2, Retbleed, SRBDS, SSB, ITS, Vmscape mitigated; Meltdown/L1TF/MDS not affected (`mmio_stale_data`: SMT vulnerable) | ✅ Healthy |
| **SEC-08** | **Live `UFW`, `AppArmor`, `ss -tulpn`, `timeshift --list`, host `~/.ssh` perms, `fwupd` refresh** | **Unverified** | Blocked by sandbox isolation / requires host terminal `sudo` (note: sandbox placeholder `~/.ssh` reported `777` — **NOT** representative of host!) | Pending host read-only check |

---

## Detailed Findings

### SEC-01 — UFW Firewall Disabled *(High)*
- **Evidence:** `/etc/ufw/ufw.conf` contains `ENABLED=no`.
- **Practical Impact:** On public or shared Wi-Fi (campus/cafe), any locally running dev server binding `0.0.0.0` (or services like LocalSend) is reachable from the LAN without host filtering.
- **Recommended Remediation:** Enable `ufw` with `default deny incoming`, `default allow outgoing`, and allow `53317/tcp` + `53317/udp` *only* on trusted LANs if using LocalSend.
- **Side Effects:** Could block unsolicited inbound LAN connections (e.g., testing web app from phone).
- **Rollback:** `sudo ufw disable`.
- **Official Ref:** Ubuntu Firewall (UFW) documentation (`man ufw`, https://help.ubuntu.com/community/UFW).

### SEC-02 — Secure Boot Disabled / Setup Mode *(Medium)*
- **Evidence:** Verified in Phase 01 via `mokutil --sb-state` (`SecureBoot disabled`, `Platform is in Setup Mode`).
- **Practical Impact:** Bootloader/kernel chain is not cryptographically verified by UEFI before OS load (mainly matters against physical evil-maid tampering).
- **Recommended Remediation:** Keep as-is until an Ubuntu 26.04 Live USB recovery drive is ready and INSYDE `1.07.14TWM6` BIOS factory keys can be reviewed manually.
- **Side Effects / Risk:** Blindly enrolling/resetting Secure Boot keys on a 2021 Clevo/Walton INSYDE BIOS can prevent booting.
- **Rollback:** Re-enter BIOS and disable Secure Boot if an unsigned module/boot entry fails.
- **Official Ref:** Ubuntu UEFI Secure Boot documentation (https://wiki.ubuntu.com/UEFI/SecureBoot).

### SEC-03 — Gather Data Sampling (`CVE-2022-40982` / Downfall) *(Medium)*
- **Evidence:** `/sys/devices/system/cpu/vulnerabilities/gather_data_sampling` reports **`Vulnerable`**. Active CPU microcode is `0x100`; installed `intel-microcode` (`3.20260210.1ubuntu2`) matches latest local `resolute/main` candidate.
- **Practical Impact:** Transient-execution side-channel affecting AVX `vgather*` instructions on Comet Lake (`i7-10510U`). Primary exposure is multi-tenant/untrusted local processes running alongside secrets — **lower risk on a single-user personal laptop** than on shared cloud servers.
- **Vendor-Supported Options:**
  1. **Preferred — Automatic Intel Microcode Updates:** Keep `unattended-upgrades` enabled so any newer Intel microcode revision installs automatically.
  2. **Software Fallback (`gather_data_sampling=force` on kernel cmdline):** Available in Linux, **but** forces AVX vector instructions off/trapped — significant performance drop in media, crypto, Python NumPy, and compilation workloads. **Not recommended** unless running untrusted multi-tenant code.
- **Side Effects:** Do **not** disable SMT/Hyper-Threading on a 4C/8T laptop (~25–35% throughput loss for minimal personal-use gain).
- **Rollback:** Remove any added kernel parameter from `/etc/default/grub` and run `sudo update-grub`.
- **Official Ref:** Intel SA-00828 / CVE-2022-40982 (https://www.intel.com/content/www/us/en/developer/articles/technical/software-security-guidance/technical-documentation/gather-data-sampling.html) & Linux kernel docs (`admin-guide/hw-vuln/gather_data_sampling.rst`).

### SEC-04 — Manual Updates Required for 6 Non-APT Apps *(Low)*
- **Evidence:** See [APPLICATION_UPDATE_POLICY.md](file:///home/mahdi/Ubuntu-Setup/docs/APPLICATION_UPDATE_POLICY.md) — `obsidian`, `onlyoffice-desktopeditors`, `localsend` (standalone `.deb`), plus `antigravity-ide`, `telegram`, `obscura` (user-level binaries) do **not** update via `sudo apt upgrade`.
- **Impact:** Outdated desktop apps can miss browser/Electron security patches over time.
- **Remediation:** Monthly 5-minute manual update check (table provided in policy doc).

### SEC-08 — Unverified Privileged Checks *(Run Manually on Host)*
Run the read-only audit script and 4 optional `sudo` read-only checks:
```bash
/home/mahdi/Ubuntu-Setup/scripts/18-security-audit.sh
sudo ufw status verbose
sudo /usr/sbin/aa-status
sudo ss -tulpn
sudo timeshift --list
```
*(Note: Sandbox showed placeholder `~/.ssh mode=777`; check real host permissions with `stat -c '%a' ~/.ssh` — should be `700` with private keys `600`!)*
