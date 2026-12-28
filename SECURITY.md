# Security Audit & Hardening Plan — HellsKitchen OS

> **Audit Mode:** Non-privileged read-only inspection. No security features were disabled, altered, or bypassed.

---

## 1. Current Security Posture Summary (Verified Phase 01)

| Control | Current Status | Risk Level | Notes |
| :--- | :--- | :--- | :--- |
| **UFW Firewall** | Installed (`0.36.2`), `/etc/ufw/ufw.conf` = **`ENABLED=no`** | **High** | Live `nftables` state unverified without `sudo`, but UFW is configured disabled |
| **Secure Boot** | **Disabled** (`Platform is in Setup Mode`) | **Medium** | Expected on some Linux installs, but leaves early boot unsigned |
| **AppArmor** | Installed (`5.0.2`), `apparmor-utils` absent | Info / Verify | Enforcement status unverified without `sudo` |
| **Unattended Upgrades** | Installed & enabled (`Update-Package-Lists "1"`, `Unattended-Upgrade "1"`) | **Good** | Automatic security patches active |
| **OpenSSH Server** | **Not installed** | **Good** | Zero remote SSH attack surface |
| **Kernel Hardening** | `kptr_restrict=1`, `dmesg_restrict=1`, taint=`0` | **Good** | Standard Ubuntu hardening defaults |
| **CPU GDS Vulnerability** | **`Gather data sampling: Vulnerable`** | **Low–Medium** | Common on Comet Lake desktop/laptop CPUs without microcode mitigation |
| **Other CPU Mitigations** | Spectre v1/v2, Retbleed, SRBDS, SSB, ITS, Vmscape: **Mitigated**; MMIO stale data: **SMT vulnerable** | **Good** | Standard Linux mitigation baseline |
| **Snap Sandboxing** | `snapd` + `prompting-client` + `desktop-security-center` active | **Good** | Firefox & system snaps isolated |
| **Antigravity APT Repo** | Signed (`antigravity-repo-key.gpg`, HTTPS) | **Good** | Verified keyring usage |
| **Ubuntu APT Mirrors** | `http://bd.archive.ubuntu.com` (GPG-signed via `ubuntu-archive-keyring.gpg`) | **Good** | Packages are cryptographically verified by APT; optionally switch to HTTPS mirror |

---

## 2. Prioritized Hardening Plan (Pending User Approval)

### Priority 1 — Enable Host Firewall (Phase 04)
```bash
# Planned commands — DO NOT run yet
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
sudo ufw status verbose
```
*Tradeoff:* Blocks unsolicited inbound connections on public Wi-Fi while allowing all outbound browsing, package updates, and dev calls. If you later run local LAN services (e.g., KDE Connect, local web preview), add explicit LAN-only allow rules.

### Priority 2 — Verify AppArmor & Audit Services (Phase 04)
- Install `apparmor-utils` and verify `sudo aa-status` shows active profiles in enforce mode.
- Confirm no unexpected listening ports (`ss -tulpn`).
- Keep `openssh-server` uninstalled unless remote access is explicitly needed (if installed later: key-only auth, disable root login, firewall limit).

### Priority 3 — Secure Boot Evaluation *(Proceed with Caution!)*
> [!CAUTION]
> **Current state: `SecureBoot disabled` + `Platform is in Setup Mode`.**  
> Because this is a 2021 **Clevo/Walton INSYDE BIOS (`1.07.14TWM6`)**, changing Secure Boot keys blindly can cause a boot lockout or invalidate UEFI boot entries.  
> **Recommendation:** Do **NOT** flip BIOS Secure Boot / Platform Key settings until Phase 02 backup is complete, a live Ubuntu USB recovery drive is on hand, and BIOS PK enrollment is manually verified. Ubuntu 26.04 ships `shim-signed` and `grub-efi-amd64-signed`, so standard Microsoft/Canonical UEFI Secure Boot works *if* factory keys are restored safely in BIOS.

### Priority 4 — CPU Vulnerability Posture (`GDS` / `MMIO`)
- `Gather data sampling` (`Downfall`): Comet Lake client microcode (`0x100`) may remain vulnerable unless explicitly mitigated or kernel updates ship newer microcode.
- Keep `intel-microcode` automatically updated via APT / unattended upgrades.
- **Do NOT disable SMT/Hyper-Threading** on a 4C/8T laptop unless running hostile untrusted multi-tenant workloads — the 30%+ performance penalty outweighs the risk for a single-user workstation.

### Priority 5 — Repository, Dev & Credential Hygiene (Phases 07–08)
- Prefer **SSH keys (Ed25519)** with passphrase + GNOME Keyring/ssh-agent for Git.
- Never run random `curl | bash` scripts without inspecting source first (prefer APT / verified release tarballs / Flatpak).
- Never store API keys, tokens, or passwords inside `/home/mahdi/Ubuntu-Setup` (ensure `.gitignore` excludes secrets & backups if initialized as a Git repo).
- Use **rootless Podman or Docker** awareness: adding a user to the `docker` group grants effective root privileges.
- Keep Flatpak app permissions minimal (`Flatseal` optional).

### Priority 6 — Privacy & Telemetry Review
- Optionally review Ubuntu telemetry/crash reporting preferences (`apport`, `ubuntu-report`) in **Settings → Privacy & Security**.
- Check `geoclue-demo-agent.desktop` and microphone/webcam permissions via `desktop-security-center` / GNOME Privacy settings.

---

## 3. Redaction & Workspace Confidentiality Rules

The following items are **strictly excluded / redacted** from all reports and any future version-controlled commits:
- Disk/partition UUIDs, `/etc/machine-id`
- Hardware serial numbers, MAC addresses, Wi-Fi SSIDs/BSSIDs, IP addresses
- Username/hostname identifiers in runtime logs
- `fwupd` unique Device IDs, PipeWire session cookies
- Any personal files, SSH keys, browser profiles, or credentials
