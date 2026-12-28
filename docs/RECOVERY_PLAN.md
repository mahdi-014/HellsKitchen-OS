# Recovery & Timeshift Snapshot Plan

**Root Filesystem:** `/dev/sda2` — `ext4` (`468G` formatted, `13G` used, `432G` free, **3%** used)  
**Timeshift Status:** **NOT installed** (available in official Ubuntu `resolute/universe`)  
**Action Taken:** Planning & APT metadata verification only — **nothing installed or snapshotted yet**.

---

## 1. Timeshift Repository Compatibility Check

Verified via `apt-cache policy timeshift` & `apt-cache show timeshift`:

| Field | Value |
| :--- | :--- |
| **Package** | `timeshift` |
| **Installed** | `(none)` |
| **Candidate Version** | `25.12.4-1` |
| **Repository** | `http://bd.archive.ubuntu.com/ubuntu resolute/universe amd64` |
| **Installed Size** | `4.3 MB` (`4,317 kB`) |
| **Key Dependencies** | `rsync` (already installed), `cron`, `psmisc`, GTK3/VTE/xapp libs |
| **Snapshot Mode** | **`RSYNC`** *(required for `ext4`; Btrfs mode is NOT applicable)* |

---

## 2. Required Installation & Snapshot Commands *(Awaiting Approval)*

```bash
# 1. Install Timeshift from official Ubuntu 26.04 universe repo
sudo apt update && sudo apt install -y timeshift

# 2. Verify CLI version
timeshift --version

# 3. Create initial on-demand RSYNC baseline snapshot
sudo timeshift --create --comments "pre-hellskitchen-os baseline" --tags O

# 4. Verify snapshot is listed and readable
sudo timeshift --list
```

*(Alternatively, launch `sudo timeshift-gtk` once to configure RSYNC device = `/dev/sda2`, schedule, and exclusions visually.)*

---

## 3. Recommended Snapshot Location, Sizing & Exclusions

- **Snapshot Location:** `/dev/sda2` → `/timeshift/snapshots/` *(same disk until an external USB SSD/HDD is connected; see limitations below).*
- **Estimated Storage Requirements:**
  - Initial baseline snapshot (`13G` system minus `/home` & swap): **~10–12 GB**
  - Subsequent incremental RSYNC snapshots (hard-linked): **~1–3 GB** delta each during customization phases
  - Total budget for 4–5 snapshots: **~20–30 GB** (comfortable against **432 GB free**, ~7% disk usage)
- **Recommended Exclusion Rules:**
  - **Exclude `/home/**`** (Timeshift is designed for OS/system rollback; back up dotfiles/project configs separately via `Ubuntu-Setup/backups/` and Git/external drive)
  - **Exclude `/root/**`** (or keep minimal configs only if needed)
  - **Exclude `/swap.img`** (auto-excluded by Timeshift; saves 4 GB per snapshot)
  - **Exclude `/tmp/**`, `/var/cache/apt/archives/**`, `/var/tmp/**`**
  - **Exclude `/timeshift/**`** (auto-excluded)
- **Recommended Retention Policy:**
  - **On-Demand (`O`):** Keep pre-change tags (`pre-hellskitchen-os`, `pre-phase06-theme`) until v1.0 is stable (cap **3–5** total)
  - **Scheduled:** Optional **Weekly = 2**, **Monthly = 1** (disable Daily/Hourly to reduce SATA SSD write wear and avoid clutter)

---

## 4. Restoration Procedure

### A. System Still Bootable (GUI or Terminal)
```bash
sudo timeshift --list
sudo timeshift --restore
# Choose snapshot -> keep /dev/sda2 as / and /dev/sda1 as /boot/efi -> reboot
```

### B. System Unbootable (Kernel / GRUB / Driver Failure)
1. First try GRUB **Advanced options for Ubuntu** → boot older installed kernel (`7.0.0-30-generic`).
2. If still unbootable, boot an **Ubuntu 26.04 Live USB** ("Try Ubuntu").
3. Connect to internet (or carry offline `.deb`), install Timeshift (`sudo apt install timeshift`), launch it, select **RSYNC** → pick `/dev/sda2`, choose the snapshot, and run **Restore** (ensure `/boot/efi` maps to `/dev/sda1`).
4. Reboot cleanly.

---

## 5. Limitations of Same-Disk Snapshots

> [!WARNING]
> Snapshots stored on `/dev/sda2` protect against **bad updates, broken themes, botched configs, and driver regressions** — they do **NOT** protect against:
> - **Physical SATA SSD failure** (`WALTON WS151`)
> - **Accidental partition deletion / filesystem corruption**
> - **Theft, loss, or electrical surge**
> - **Personal data loss inside `/home`** (if excluded from Timeshift)

**Mitigation:** Periodically mirror `/home/mahdi/Ubuntu-Setup/backups/` and essential personal files to an **external drive** or encrypted cloud storage.
