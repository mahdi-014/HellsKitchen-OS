# System Audit Report — HellsKitchen OS

**Audit Date:** 2026-12-26 (+06:00)  
**Mode:** Read-only, non-privileged (no `sudo` executed, no files modified outside workspace)  
**Redaction Policy:** UUIDs, usernames, hostnames, serial numbers, hardware Device IDs, cookies, MAC addresses, and SSIDs are redacted. Unaccessible privileged fields are explicitly marked **Unverified**.

---

## 1. Operating System & Kernel

| Field | Value |
| :--- | :--- |
| **Distribution** | Ubuntu 26.04.1 LTS (Resolute Raccoon) |
| **Version ID / Codename** | `26.04` / `resolute` |
| **Kernel** | `Linux 7.0.0-56-generic #56-Ubuntu SMP PREEMPT_DYNAMIC x86_64 GNU/Linux` |
| **Alternate Installed Kernel** | `linux-image-unsigned-7.0.0-30-generic` (`7.0.0-30.30`) |
| **Kernel Meta-Packages** | `linux-generic-hwe-24.04` (`7.0.0-56.56`, transitional), `linux-generic-hwe-26.04` (`7.0.0-56.56`) |
| **Kernel Taint** | `0` (clean, untainted) |
| **Kernel Command Line** | `BOOT_IMAGE=/boot/vmlinuz-7.0.0-56-generic root=UUID=[REDACTED-ROOT-UUID] ro quiet splash crashkernel=2G-4G:320M,4G-32G:512M,32G-64G:1024M,64G-128G:2048M,128G-:4096M` |
| **Uptime at Audit** | 2h 48m (load average: `1.46, 1.05, 0.54`) |
| **Init System** | `systemd` (host booted normally; sandboxed sub-shell masked PID 1; live metrics queried separately) |

> [!NOTE]
> The `crashkernel=...4G-32G:512M...` parameter reserves **512 MB** of RAM for `kdump-tools` kernel crash dumps. This is an optimization candidate for a personal workstation.

---

## 2. CPU Architecture & Capabilities

| Field | Value |
| :--- | :--- |
| **Model** | Intel Core i7-10510U CPU @ 1.80 GHz (`Family 6, Model 142, Stepping 12`) |
| **Topology** | 1 socket, 4 physical cores, 8 logical threads (`HT`/`SMT` active) |
| **Frequency Range** | `400 MHz` min – `4900 MHz` max (turbo enabled: `no_turbo=0`) |
| **Scaling Driver / Status** | `intel_pstate` (`active`) |
| **Governor / EPP** | `powersave` / `balance_performance` |
| **Available Governors** | `performance`, `powersave` |
| **Available EPP** | `default`, `performance`, `balance_performance`, `balance_power`, `power` |
| **Caches** | L1d: 128 KiB (4×), L1i: 128 KiB (4×), L2: 1 MiB (4×), L3: 8 MiB (1×) |
| **Virtualization** | `VT-x` (`kvm_intel` module loaded) |
| **Notable ISA Extensions** | `AVX`, `AVX2`, `FMA`, `AES-NI`, `BMI1/2`, `SGX`, `HWP`, `HWP_EPP`, `INTEL_PT` |

---

## 3. GPU, Graphics Driver & Acceleration

| Field | Value |
| :--- | :--- |
| **GPU** | Intel Corporation CometLake-U GT2 [UHD Graphics] `[8086:9b41]` (rev 02) |
| **Subsystem** | Clevo/Kapok Computer `[1558:40c1]` |
| **Kernel Driver** | `i915` (loaded, 42 references) |
| **DRI Nodes** | `/dev/dri/card1`, `/dev/dri/renderD128` |
| **Vulkan Driver** | `mesa-vulkan-drivers` `26.2.4-1ubuntu1~26.04.1` (installed) |
| **VA-API Library** | `libva2` `2.23.0-1ubuntu1.1` (installed) |
| **VA-API Intel Driver** | **NOT installed** (`intel-media-va-driver` / `intel-media-va-driver-non-free` / `i965-va-driver` absent) |
| **Diagnostic Tools** | `glxinfo` (`mesa-utils`), `vulkaninfo` (`vulkan-tools`), `vainfo` — **NOT installed** |
| **i915 Runtime Params** | `enable_fbc`, `enable_guc`, `enable_psr` — **Unverified** (permission denied without `sudo`) |
| **3D / Vulkan / VA-API Runtime** | **Unverified** (diagnostic utilities absent) |

---

## 4. RAM, Swap & Memory Usage

| Metric | Value |
| :--- | :--- |
| **Physical Class** | 16 GB |
| **OS-Visible `MemTotal`** | `15,532,156 kB` (`14.81 GiB` / `free -h`: `14Gi`) |
| **Used (at audit)** | `5.6 GiB` (desktop + browser + Antigravity IDE active) |
| **Shared (`tmpfs`/SHM)** | `1.7 GiB` |
| **Buff/Cache** | `5.0 GiB` |
| **Available** | `9.2 GiB` |
| **Swap** | `4.0 GiB` swapfile (`/swap.img`, priority `-1`, `0 B` used) |
| **Zswap / Zram** | Disabled (`Zswap: 0 kB`, `zram-tools` not installed) |
| **DIMM Layout / Speed** | **Unverified** (requires `dmidecode` / `sudo`) |
| **Key `sysctl` Defaults** | `vm.swappiness=60`, `vm.vfs_cache_pressure=100`, `vm.dirty_ratio=20`, `vm.dirty_background_ratio=10`, `fs.inotify.max_user_watches=65536` |

---

## 5. Storage Type & Filesystem

| Field | Value |
| :--- | :--- |
| **Device** | `/dev/sda` — `WALTON WS1512 51` (SATA SSD, `ROTA=0`, `TRAN=sata`) |
| **Capacity** | `512,110,190,592` bytes (`512.1 GB` decimal / `476.9 GiB` binary) |
| **I/O Scheduler** | `mq-deadline` (`none [mq-deadline]`) |
| **Root Filesystem** | `ext4` (`468G` formatted, `13G` used, `432G` free, **3%**) |
| **TRIM Automation** | `fstrim.timer` **enabled** |
| **SMART Health / Wear** | **Unverified** (`smartctl` not checked / requires `sudo`) |

---

## 6. Disk Partitions & Mount Points

| Partition | Size | Filesystem | Mount Point | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `/dev/sda1` | `1.05 GiB` (`1,127,219,200 B`) | `vfat` | `/boot/efi` | UUID `[REDACTED-EFI-UUID]`, `defaults 0 1` |
| `/dev/sda2` | `475.9 GiB` (`510,980,521,984 B`) | `ext4` | `/` | UUID `[REDACTED-ROOT-UUID]`, `defaults 0 1` |
| `/swap.img` | `4.0 GiB` | `swap` | (swap) | Priority `-1` |
| `loop0`–`loop12` | 4K–614.5M | squashfs | `/snap/*` | 13 mounted Snap packages |

---

## 7. GNOME Version

| Component | Package Version |
| :--- | :--- |
| **GNOME Shell** | `50.1` (`50.1-0ubuntu1.5`) |
| **Mutter** | `50.1-0ubuntu2.6` |
| **GDM** | `50.3-0ubuntu0.2` |
| **GTK 4** | `4.22.4+ds-0ubuntu0.2` |
| **Nautilus (Files)** | `1:50.2.2-0ubuntu0.2` |
| **GNOME Control Center** | `1:50.3-0ubuntu0.3` |
| **Ptyxis (Terminal)** | `50.1-1ubuntu2` (`gnome-terminal` and `gnome-console` not installed) |
| **GSettings Schemas** | `50.0-1ubuntu2` |

---

## 8. Wayland or X11 Session

- **Active Session:** `XDG_SESSION_TYPE=wayland` (`XDG_CURRENT_DESKTOP=ubuntu:GNOME`, `DESKTOP_SESSION=ubuntu`)
- **Available Sessions:** `/usr/share/wayland-sessions/ubuntu.desktop` only
- **X11 Sessions:** `/usr/share/xsessions/` **does not exist** (pure Wayland desktop baseline, standard in Ubuntu 26.04)

---

## 9. Monitor Resolution & Refresh Rate

Parsed directly from hardware EDID descriptors:

| Connector | State | Panel / Manufacturer | Resolution & Refresh Rates |
| :--- | :--- | :--- | :--- |
| `card1-eDP-1` | Connected, Enabled | Built-in (`CMN` — Chimei Innolux) | `1920×1080 @ 60.01 Hz` (152.84 MHz), `1920×1080 @ 40.00 Hz` (101.89 MHz) |
| `card1-HDMI-A-2` | Connected, Enabled | External (`HCS`, model `WDF13C22I`) | `1920×1080 @ 60.00 Hz` (148.50 MHz), plus 1080i/1680×1050/1600×900 |
| `card1-DP-1` | Disconnected | — | — |
| `card1-HDMI-A-1` | Disconnected | — | — |

---

## 10. Installed GNOME Extensions

All 7 system-bundled extensions in `/usr/share/gnome-shell/extensions/` are **enabled**:

1. `ubuntu-dock@ubuntu.com`
2. `ubuntu-appindicators@ubuntu.com`
3. `tiling-assistant@ubuntu.com`
4. `ding@rastersoft.com` (Desktop Icons NG)
5. `snapd-prompting@canonical.com`
6. `snapd-search-provider@canonical.com`
7. `web-search-provider@ubuntu.com`

**User-installed extensions:** None.  
**Management tools:** `gnome-shell-extension-manager`, `gnome-tweaks`, `dconf-editor` are **not installed** (`dconf-cli` `0.49.0-4` is installed).

---

## 11. Wi-Fi & Bluetooth Hardware

| Device | Hardware / ID | Driver | Live State |
| :--- | :--- | :--- | :--- |
| **Wi-Fi** | Intel Dual Band Wi-Fi 5 Wireless-AC 9462 (`8086:02f0` / `8086:02a4`, 80 MHz, **1×1** CNVi Jefferson Peak) | `iwlwifi` / `iwlmvm` | `wlp0s20f3`: connected, **unblocked** |
| **Bluetooth** | Intel Bluetooth 9460/9560 Jefferson Peak (`8087:0aaa`, USB) | `btusb` / `btintel` | `hci0`: **Soft blocked: yes**, Hard blocked: no |
| **Ethernet** | Realtek RTL8111/8168/8211/8411 Gigabit (`10ec:8168`, rev 12) | `r8169` | `enp1s0f1`: unavailable (cable unplugged) |

---

## 12. Audio & Microphone

- **Sound Server:** `PipeWire 1.6.2` + `WirePlumber 0.5.13` (PulseAudio not installed; `alsa-utils 1.2.15.2` installed)
- **Active Default Sink:** `USB Advanced Audio Device Analog Stereo` (C-Media Electronics `0d8c:025b`, vol `0.48`)
- **Active Default Source:** `USB Advanced Audio Device Mono` (vol `1.00`)
- **Card 0 (`HDA Intel PCH` / `8086:02c8`):** Using `snd_hda_intel` (`snd_intel_dspcfg.dsp_driver=0`). Exposes **ONLY HDMI outputs** (`00-03`, `00-07`, `00-08` — Codec `Intel Kabylake HDMI`, `0x8086280b`).
- **Internal Analog Speakers/Mic:** **NOT exposed** in ALSA/PipeWire — requires investigation in Phase 02/03 (hardware routing, BIOS setting, or SOF/HDA quirk).
- **Webcam:** `BisonCam,NB Pro` (`5986:9102`, V4L2 detected and active in PipeWire).

---

## 13. Battery Health & Capacity

| Metric | Value |
| :--- | :--- |
| **Technology / Status** | Li-ion, `fully-charged` (on AC) |
| **Design Capacity** | `3,175 mAh` / **`36.195 Wh`** (`11.4 V` nominal) |
| **Current Full Capacity** | `2,223 mAh` / **`25.3422 Wh`** (`12.698 V` current) |
| **Estimated Health** | **`70.02%`** (~30% degradation) |
| **Cycle Count** | `0` / `N/A` (not reported by EC) |
| **Charge Threshold Control** | **Not supported** (`charge_control_*_threshold` absent in sysfs) |

---

## 14. Power Management

| Component | Status |
| :--- | :--- |
| **Active Daemon** | `power-profiles-daemon 0.30-2` (current profile: **`balanced`**) |
| **Thermal Daemon** | `thermald 2.5.11-0ubuntu1.1` (installed & enabled) |
| **UPower** | `upower 1.91.1-1` (installed) |
| **Not Installed** | `tlp`, `tuned`, `tuned-ppd`, `acpid`, `powertop`, `lm-sensors` |
| **Live Temperatures (idle/light)** | `acpitz`: `46°C`, `pch_cannonlake`: `40°C`, `x86_pkg_temp`: `55°C`, `iwlwifi_1`: `33°C` |
| **Backlight** | `intel_backlight` (`33223 / 120000` ≈ 27.7%) |

---

## 15. Boot Performance

```text
Startup finished in:
  3.381s (firmware) + 4.589s (loader) + 1.064s (kernel) + 1.960s (initrd) + 11.371s (userspace)
= 22.367s total (graphical.target reached at 11.371s in userspace)
```

**Top Slowest Units (`systemd-analyze blame`):**
1. `plymouth-quit-wait.service` — `7.185s`
2. `NetworkManager-wait-online.service` — `5.846s`
3. `dev-rfkill.device` — `3.015s`
4. `dev-tpm0.device` — `2.723s`
5. `serial8250` TTY devices — `~2.60s` each (parallel)
6. `kdump-tools.service` — `783ms` (in critical chain)

---

## 16. Failed System Services

- **System units (`systemctl --failed`):** `0` failed units
- **User units (`systemctl --user --failed`):** `0` failed units

---

## 17. Installed Development Tools

| Category | Installed | Not Installed |
| :--- | :--- | :--- |
| **Core VCS & Build** | `git 2.53.0`, `gcc 15.2.0`, `g++ 15.2.0`, `make 4.4.1`, `build-essential` | `gh`, `cmake`, `ninja`, `pkg-config`, `sassc` |
| **Languages** | `python3 3.14.4` | `pip3`, `pipx`, `uv`, `python3-venv`, `node`, `npm`, `pnpm`, `yarn`, `bun`, `rustc`, `cargo`, `go`, `java`, `javac` |
| **Containers** | — | `docker`, `podman` |
| **Shell & CLI** | `curl 8.18.0`, `wget 1.25.0`, `jq 1.8.1`, `rsync 3.5.2`, `unzip`, `zip` | `zsh`, `fish`, `tmux`, `nvim`, `vim`, `rg`, `fd`, `fzf`, `bat`, `eza`, `zoxide`, `btop`, `htop`, `fastfetch`, `stow`, `starship` |
| **Editors / IDEs** | `antigravity-app` | `code` (VS Code) |
| **Backup Tools** | `rsync 3.5.2` | `timeshift`, `borgbackup`, `restic`, `rclone` |

---

## 18. Package Managers & Repositories

- **APT Sources:**
  - `/etc/apt/sources.list.d/ubuntu.sources` — `http://bd.archive.ubuntu.com/ubuntu/` (`resolute`, `resolute-updates`, `resolute-backports`, components: `main restricted universe multiverse`) + `http://security.ubuntu.com/ubuntu/` (`resolute-security`)
  - `/etc/apt/sources.list.d/antigravity-app.list` — `https://us-central1-apt.pkg.dev/projects/antigravity-auto-updater-dev/`
- **Debian Packages Installed:** `1,618`
- **Snap:** `snapd 2.76.2` (13 snaps installed, including `firefox 154.0-1`, `snap-store`, `firmware-updater`, `desktop-security-center`, `prompting-client`)
- **Flatpak / Homebrew:** Not installed
- **Locales:** `en_US.utf8`, `en_GB.utf8`, `en_IN.utf8` and other English variants (**no `bn_BD.utf8` locale generated yet**)
- **Bangla Support Status:** `Noto Sans Bengali` (via `fonts-noto-core`) and `m17n-db` Bangla maps (`bn-probhat`, `bn-unijoy`, `bn-national-jatiya`, `bn-itrans`, etc.) are **present**; `ibus-m17n`, `ibus-avro`, and extra Bangla fonts (`fonts-beng-extra`, `fonts-lohit-beng-bengali`) are **not installed**; active input sources: `[('xkb', 'us')]`.

---

## 19. Security Configuration

| Control | Status |
| :--- | :--- |
| **Secure Boot** | **Disabled** (`Platform is in Setup Mode`) |
| **UFW Firewall** | Installed (`0.36.2-9build1`), `/etc/ufw/ufw.conf` = **`ENABLED=no`**; live `nftables` rules **Unverified** (requires `sudo`) |
| **AppArmor** | Installed (`5.0.2-0ubuntu1~26.04.1`), `apparmor-utils` not installed; active profile enforcement **Unverified** (requires `sudo`/securityfs) |
| **Unattended Upgrades** | Installed (`2.12ubuntu9`), `APT::Periodic::Update-Package-Lists "1"`, `Unattended-Upgrade "1"` |
| **OpenSSH Server** | **Not installed** (good — reduced attack surface) |
| **Hardening Tools** | `fail2ban`, `auditd`, `firejail` not installed (`bubblewrap 0.11.1` installed) |
| **Kernel Restrictions** | `kptr_restrict=1`, `dmesg_restrict=1`, `unprivileged_userns_clone=1` |
| **CPU Vulnerabilities** | **`Gather data sampling: Vulnerable`**; `Mmio stale data`: mitigated (SMT vulnerable); `Spectre v1/v2`, `Retbleed`, `SRBDS`, `Spec store bypass`, `Indirect target selection`, `Vmscape`: mitigated |

---

## 20. Firmware & Driver Status

| Package / Firmware | Status |
| :--- | :--- |
| **BIOS** | `INSYDE Corp. 1.07.14TWM6` (`05/04/2021`) — likely no OEM Linux LVFS updates; **check manually only if needed** |
| **Intel ME Firmware** | `14.0.10.1204` |
| **Intel Microcode** | `intel-microcode 3.20260210.1ubuntu2` (CPU revision `0x00000100`) |
| **`linux-firmware`** | `20260319.git217ca6e4.1ubuntu` (includes `iwlwifi-9000-*` and `/lib/firmware/intel/sof/`) |
| **`fwupd`** | `2.1.6-3ubuntu4~26.04.1` (installed; live remote refresh not run to stay offline/read-only) |
| **Intel TPM** | `500.14.0.0` |
| **`sof-firmware`** | Standalone package not installed (firmware blobs already present via `linux-firmware`) |

---

## 21. Existing Desktop Configuration

| GSettings Key | Current Value |
| :--- | :--- |
| `color-scheme` | `'prefer-dark'` |
| `gtk-theme` / `icon-theme` / `cursor-theme` | `'Yaru-dark'` / `'Yaru-dark'` / `'Yaru'` |
| `font-name` / `monospace-font-name` | `'Ubuntu Sans 11'` / `'Ubuntu Sans Mono 11'` |
| `enable-animations` | `true` |
| `text-scaling-factor` | `1.0` |
| `input-sources` | `[('xkb', 'us')]` |
| `dash-to-dock dock-position` | `'BOTTOM'` |
| `dash-to-dock extend-height` | `false` (already floating!) |
| `dash-to-dock dock-fixed` / `autohide` | `false` / `true` |
| `dash-to-dock background-opacity` | `0.80` (`transparency-mode='DEFAULT'`) |
| `dash-to-dock dash-max-icon-size` | `38` |
| `dash-to-dock show-trash` / `show-mounts` | `true` / `true` |

---

## 22. Potential Hardware Limitations

1. **Battery Wear (70.0% Health):** ~25.3 Wh remaining capacity limits unplugged sessions; no EC charge threshold control exposed in Linux.
2. **SATA SSD (not NVMe):** Max sequential throughput capped at ~500–550 MB/s (still snappy for desktop & dev, slower for giant container builds).
3. **1×1 Wi-Fi 5 (AC 9462):** Max PHY link rate ~433 Mbps on 5 GHz (single spatial stream).
4. **No Internal Analog Audio Codec Detected:** Only HDMI audio on `card0`; currently reliant on USB audio device (`C-Media`).
5. **10th-Gen Intel Comet Lake GT2 iGPU:** Capable for dual 1080p60 + Quick Sync, **not** suited for heavy stacked real-time blur across many surfaces or high-refresh/4K compositing.
6. **15W U-Series Thermal Envelope (4C/8T):** Sustained all-core builds will throttle unless kept well-ventilated and tuned with `thermald`.
7. **Old Insyde BIOS (2021) + Secure Boot Setup Mode:** Vendor BIOS updates are unlikely; Secure Boot enrollment requires caution to avoid boot lockouts.
8. **GNOME Shell 50.1 Extension Ecosystem Lag:** Because Ubuntu 26.04.1 ships GNOME 50.1, some third-party extensions may lag in official support.
9. **512 MB RAM Reserved by `crashkernel`:** Reduces available memory from ~15.3 GiB to `14.8 GiB` unless disabled.
