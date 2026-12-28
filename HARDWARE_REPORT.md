# Hardware Report — Walton Tamarind EX7 Pro

**Audit Date:** 2026-12-26  
**Chassis OEM:** Clevo/Kapok Computer (`1558:40c1`), Chassis Type `10` (Notebook)  
**Vendor / Product:** `WALTON` / `TAMARIND EX7 Pro`  
**Motherboard:** `WALTON` / `WTEX41U7BL`  
**BIOS:** `INSYDE Corp.` `1.07.14TWM6` (`05/04/2021`)

---

## 1. Core Compute & Platform

| Subsystem | Hardware / PCI ID | Driver | Notes |
| :--- | :--- | :--- | :--- |
| **Host Bridge / DRAM** | Intel Comet Lake-U v1 4c `[8086:9b61]` (rev 0c) | `skl_uncore` | 16 GB class; DIMM slot/speed **Unverified** (requires `sudo dmidecode`) |
| **CPU** | Intel Core i7-10510U (4C/8T, 1.80–4.90 GHz) | `intel_pstate` | 8 MiB L3, VT-x, AVX2, AES-NI |
| **iGPU** | Intel CometLake-U GT2 [UHD Graphics] `[8086:9b41]` (rev 02) | `i915` | Supports OpenGL 4.6, Vulkan (Mesa), VA-API H.264/HEVC/VP9 |
| **Thermal Subsystem** | Intel Comet Lake Thermal `[8086:02f9]` | `intel_pch_thermal` | `thermald` active |
| **Management Engine** | Intel Comet Lake MEI `[8086:02e0]` | `mei_me` | ME FW `14.0.10.1204` |
| **LPC / eSPI** | Intel Comet Lake PCH-LP `[8086:0284]` | — | Platform controller |
| **SMBus / SPI Flash** | `[8086:02a3]` / `[8086:02a4]` | `i801_smbus` / `intel-spi` | System buses |
| **I2C Serial IO** | `[8086:02e8]`, `[8086:02e9]` | `intel-lpss` | Likely touchpad / HID-I2C |
| **USB Controller** | Intel Comet Lake PCH-LP USB 3.1 xHCI `[8086:02ed]` | `xhci_hcd` | Root hubs: USB 2.0 & USB 3.0 |
| **SATA Controller** | Intel Comet Lake SATA AHCI `[8086:02d3]` | `ahci` | Connected to boot SSD |
| **Card Reader** | Realtek RTL8411B PCIe Card Reader `[10ec:5287]` | `rtsx_pci` | SD/MMC support (`rtsx_pci_sdmmc`) |
| **TPM** | Intel TPM (`MSFT0101:00`) | `tpm` | FW `500.14.0.0` |

---

## 2. Memory & Storage

- **Memory:** 16 GB class DDR4 (exact DDR4-2666/2400 clock & single vs dual-channel **Unverified** — requires `sudo dmidecode -t memory`). OS sees `14.81 GiB` (`crashkernel` holds `512 MB`).
  - *Note:* If running single-channel RAM, Intel UHD GT2 memory bandwidth and iGPU smoothness are noticeably lower than dual-channel. Worth verifying when comfortable.
- **Primary Drive:** `WALTON WS1512 51` (`sda`) — **SATA SSD** (`512.1 GB` / `476.9 GiB`, `ROTA=0`, `mq-deadline`).
  - Partitioning: `1.05 GiB` EFI (`/boot/efi`) + `475.9 GiB` `ext4` (`/`).
  - *Upgrade potential:* Check physical service manual before buying — chassis may have an M.2 PCIe slot (PCIe Root Ports `#9` and `#10` exist, though `#9` is used by Realtek `01:00.x`; `#10` availability **Unverified**).

---

## 3. Displays & Video Outputs

| Output | Status | Hardware Details | Verified Modes |
| :--- | :--- | :--- | :--- |
| `eDP-1` | Active | Internal panel (`CMN` — Chimei Innolux) | `1920×1080 @ 60.01 Hz`, `1920×1080 @ 40.00 Hz` |
| `HDMI-A-2` | Active | External (`HCS` `WDF13C22I`) | `1920×1080 @ 60.00 Hz` (+ interlaced & lower modes) |
| `HDMI-A-1` | Empty | Unconnected port | — |
| `DP-1` | Empty | Unconnected port (likely USB-C/miniDP) | — |

> [!TIP]
> The internal `CMN` panel natively advertises a **`40.00 Hz` EDID mode**, which can optionally be tested for battery savings on long unplugged sessions, though 60 Hz is preferred for smooth UI animations.

---

## 4. Networking & Wireless

- **Wi-Fi:** Intel Wireless-AC 9462 (`8086:02f0` / `8086:02a4`, Jefferson Peak CNVi, `iwlwifi` / `iwlmvm`) — Wi-Fi 5 (802.11ac), 80 MHz, **1×1 stream** (~433 Mbps max PHY).
- **Bluetooth:** Intel Jefferson Peak (`8087:0aaa`, `btusb`) — currently **soft-blocked**.
- **Ethernet:** Realtek RTL8111/8168/8211/8411 Gigabit (`10ec:8168`, `r8169`) — port currently unplugged.

---

## 5. Audio, Webcam & Connected USB Peripherals

| Bus / ID | Device | Status |
| :--- | :--- | :--- |
| PCI `00:1f.3` (`8086:02c8`) | Intel Comet Lake PCH-LP cAVS | `snd_hda_intel` active; **only HDMI codecs exposed (`0x8086280b`)** |
| USB `0d8c:025b` | C-Media Electronics USB Advanced Audio Device | **Active default sink & mic** via PipeWire |
| USB `5986:9102` | Bison Electronics `BisonCam,NB Pro` | Detected (V4L2 video source active) |
| USB `09da:c10a` | A4Tech USB Mouse | Connected |
| USB `09da:2403` | A4Tech 2.4G Wireless Device | Connected |
| USB `8087:0aaa` | Intel Bluetooth 9460/9560 | Soft-blocked |

> [!WARNING]
> **Internal Audio Codec Investigation Needed:** No analog codec (e.g., Realtek ALC255/ALC269) appears under `/proc/asound/card0/codec*`. Before blaming Linux drivers, check whether internal speakers/jack work in BIOS/headphones or require `snd-intel-dspcfg` / SOF testing in Phase 03.

---

## 6. Power, Battery & Thermal Sensors

- **Battery (`BAT0`):** Li-ion, `36.195 Wh` design / `25.3422 Wh` full (**`70.02%` health**, ~30% wear). Cycle count reported as `0` (EC limitation).
- **Charge Thresholds:** **Not exposed** by kernel/EC on this Clevo/Walton board.
- **Available `hwmon` Sensors:**
  - `hwmon0`: `AC`
  - `hwmon1`: `acpitz` (`46°C` at audit)
  - `hwmon2`: `BAT0`
  - `hwmon3`: `pch_cannonlake` (`40°C` at audit)
  - `hwmon4`: `coretemp` (Intel CPU package/cores; `x86_pkg_temp` `55°C` at audit)
  - `hwmon5`: `iwlwifi_1` (`33°C` at audit)
- **Backlight:** `intel_backlight` (`0`–`120000`, currently `33223`).

---

## 7. Hardware Capability Assessment for HellsKitchen OS

| Goal | Hardware Suitability | Verdict |
| :--- | :--- | :--- |
| Catppuccin Mocha dark UI & icons | Excellent | Zero overhead |
| Floating dock & smooth animations | Very Good | Lightweight extensions recommended |
| Glassmorphism / blur | Moderate | **Use sparingly** (top bar / dock / launcher, avoid heavy live window blur on UHD GT2) |
| Dual 1080p60 developer workflow | Very Good | Well within Comet Lake GT2 limits |
| Hardware video decode (YouTube/local) | Excellent (once configured) | Needs `intel-media-va-driver-non-free` |
| Docker / local dev servers / IDEs | Good | 4C/8T + ~15 GiB usable RAM handles typical web/app stacks comfortably |
| All-day unplugged battery life | **Limited** | 25.3 Wh remaining ≈ 2.5–4 hrs light dev; plan AC usage & power-saver profile |
| Local AI / heavy 3D / gaming | Not suited | CPU-only / UHD GT2 iGPU |
