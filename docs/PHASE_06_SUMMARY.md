# Recovery Preparation & Hardware Verification Summary

**Date:** 2026-12-26 (+06:00)  
**Project:** HellsKitchen OS  
**Execution Mode:** Strictly read-only + workspace backup (zero `sudo`, zero installs, zero system modifications, zero sandbox bypasses)

---

## 1. Deliverables Created

- [BASELINE_BACKUP.md](file:///home/mahdi/Ubuntu-Setup/docs/BASELINE_BACKUP.md) — Verified backup inventory (`14/14` SHA-256 OK) + host `dconf` capture script
- [RECOVERY_PLAN.md](file:///home/mahdi/Ubuntu-Setup/docs/RECOVERY_PLAN.md) — Timeshift `25.12.4-1` (`RSYNC` for `ext4`) plan, exclusions, retention, restore & limits
- [GRAPHICS_REPORT.md](file:///home/mahdi/Ubuntu-Setup/docs/GRAPHICS_REPORT.md) — Intel Comet Lake GT2, `i915`, Mesa `26.2.4`, missing VA-API driver & APT metadata
- [AUDIO_REPORT.md](file:///home/mahdi/Ubuntu-Setup/docs/AUDIO_REPORT.md) — Missing `hdaudioC0D0` analog codec proof, SOF firmware verified present, non-guessing diagnosis
- [SECURITY_REPORT.md](file:///home/mahdi/Ubuntu-Setup/docs/SECURITY_REPORT.md) — GDS `Vulnerable`, `intel-microcode` up-to-date (`3.20260210.1ubuntu2`), UFW `ENABLED=no`, AppArmor & unattended upgrades

Backup folder created: `/home/mahdi/Ubuntu-Setup/backups/baseline-20261226-213620/`

---

## 2. Summary of Confirmed Issues

| Area | Finding | Severity |
| :--- | :--- | :--- |
| **Audio** | Only `hdaudioC0D2` (HDMI) enumerates on `00:1f.3`; analog codec (`hdaudioC0D0`) absent. SOF firmware & UCM2 are present; `modprobe.d` is clean. System relies on C-Media USB audio (`0d8c:025b`). | **Hardware / Codec Enumeration** |
| **Graphics** | `i915`, `/dev/dri/renderD128`, Mesa `26.2.4`, Vulkan `1.4`, and `libva2` are ready, **but no Intel VA-API media driver is installed** (no hardware video decode/encode). | **Medium (Battery/Perf)** |
| **Security — UFW** | `/etc/ufw/ufw.conf` shows `ENABLED=no` (live rules unverified without `sudo`). | **High** |
| **Security — CPU** | `gather_data_sampling: Vulnerable` (`intel-microcode` already at latest local repo candidate `3.20260210.1ubuntu2`, active rev `0x100`). | **Low–Medium** |
| **Security — Boot** | Secure Boot disabled (`Setup Mode`) — recorded in Phase 01; do not alter without recovery USB. | **Medium (Caution)** |
| **Sandbox Scope** | Live user `dconf` DB, `~/.config/monitors.xml`, `gnome-extensions list --enabled`, live `snap list`, `dmesg`, `ufw status`, `aa-status`, `PipeWire` socket were inaccessible inside sandbox (**unverified** here). | **Pending Host Step** |

---

## 3. Package Classification (Not Installed Yet)

- **Required (Recovery & Core Fixes):**
  - `timeshift` (`25.12.4-1`, `resolute/universe`) — OS snapshot recovery (`RSYNC`)
  - `intel-media-va-driver-non-free` (`26.1.2+ds1-1`, `resolute/multiverse`) — Intel Comet Lake Quick Sync VA-API
  - `vainfo` (`2.22.0+ds1-2build1`, `resolute/universe`) — verify VA-API decode/encode
- **Optional (Diagnostics & Hardening Utilities):**
  - `mesa-utils` (`9.0.0-2build1`) — `glxinfo`
  - `vulkan-tools` (`1.4.341.0+dfsg1-1`) — `vulkaninfo`
  - `apparmor-utils` — `aa-status`
  - `intel-media-va-driver` (`26.1.2+dfsg1-1`) — FOSS alternative *only* if avoiding multiverse (conflicts with `-non-free`)
- **Do NOT Install:** `i965-va-driver` (legacy pre-Gen9.5 driver).

---

## 4. Exact Commands Requiring User Approval

### Step A — Complete User-Session Backup (No `sudo`)
```bash
/home/mahdi/Ubuntu-Setup/backups/baseline-20261226-213620/capture-user-dconf.sh
```

### Step B — Read-Only Audio & Security Diagnostics (Requires `sudo`)
```bash
sudo dmesg | grep -iE 'snd_hda|sof|hdaudio|codec|alc|conexant|00:1f\.3'
sudo ufw status verbose
sudo ss -tulpn
```

### Step C — Install Recovery Snapshot Tool & Create Baseline Snapshot
```bash
sudo apt update && sudo apt install -y timeshift
sudo timeshift --create --comments "pre-hellskitchen-os baseline" --tags O
sudo timeshift --list
```

### Step D — Install Intel VA-API Acceleration & Verification Tools
```bash
sudo apt install -y intel-media-va-driver-non-free vainfo mesa-utils vulkan-tools
vainfo && glxinfo -B && vulkaninfo --summary
```

### Step E — Enable Host Firewall & Verify AppArmor
```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
sudo apt install -y apparmor-utils
sudo aa-status
```

---

## 5. Risks & Rollback Methods

- **Timeshift same-disk snapshot:** Does not protect against physical SSD failure; keep external backups of `/home`. Rollback: `sudo timeshift --restore`.
- **VA-API driver:** Low risk; rollback via `sudo apt purge -y intel-media-va-driver-non-free`.
- **UFW firewall:** May block unsolicited LAN dev traffic; rollback via `sudo ufw disable`.
- **Audio:** Zero changes proposed until `dmesg` + BIOS check confirms cause (avoids breaking working USB audio).
- **Secure Boot / CPU mitigations / `crashkernel`:** Explicitly untouched in this phase.
