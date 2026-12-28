# Audio Diagnostics Report — Missing Internal Analog Audio

**Verification Mode:** Read-only, sandboxed (zero kernel, GRUB, `modprobe`, or driver changes made)  
**Priority:** Hardware issue — requires targeted privileged log check before any fix attempt.

---

## 1. Verified Read-Only Findings

### A. Intel Audio Controller (`00:1f.3`)
- **PCI Device:** `00:1f.3 Audio device [0403]: Intel Corporation Comet Lake PCH-LP cAVS [8086:02c8]`
- **Subsystem:** `CLEVO/KAPOK Computer [1558:40c1]`
- **Kernel Driver in Use:** `snd_hda_intel` (available modules: `snd_soc_avs`, `snd_sof_pci_intel_cnl`, `snd_hda_intel`)
- **`snd_intel_dspcfg.dsp_driver`:** **`0`** (auto-detect mode)
- **`snd_hda_intel.probe_mask`:** `-1` (default, probe all codecs)
- **`snd_hda_intel.single_cmd`:** `-1` (default)
- **`snd_hda_intel.model`:** `(null)` (default)

### B. HDA Bus Codec Enumeration (`/sys/bus/hdaudio/devices/`)
- **Enumerated Codecs:** **1 only** — `hdaudioC0D2` (`Address: 2`)
  - Vendor ID: `0x8086280b`
  - Chip: **`Intel Kabylake HDMI`**
  - Power state: `D0` (active), PCM digital outputs: `HDMI 0` (`dev 3`), `HDMI 1` (`dev 7`), `HDMI 2` (`dev 8`)
- **Missing Codec:** **`hdaudioC0D0` (Address 0 — internal analog speaker/headphone/mic codec) is COMPLETELY ABSENT.**

### C. ALSA Enumeration (`aplay -l` / `arecord -l`)
- **Playback Devices (`aplay -l`):**
  - `card 0` (`HDA Intel PCH`): `device 3 (HDMI 0)`, `device 7 (HDMI 1)`, `device 8 (HDMI 2)` — **digital HDMI only**
  - `card 1` (`USB Advanced Audio Device`, C-Media `0d8c:025b`): `device 0 (USB Audio)` — **active**
- **Capture Devices (`arecord -l`):**
  - `card 1` (`USB Advanced Audio Device`): `device 0 (USB Audio)` — **only mic/input device detected**

### D. SOF Firmware & ALSA UCM2 Availability
- **SOF Firmware (`/lib/firmware/intel/sof/`):** **PRESENT** (provided by `linux-firmware 20260319`)
  - `sof-cml.ri -> intel-signed/sof-cml.ri -> sof-cnl.ri`
  - `sof-cml.ldc -> sof-cnl.ldc`
- **SOF Topologies (`/lib/firmware/intel/sof-tplg/`):** **PRESENT** (`sof-hda-generic*.tplg`, `sof-cml-*.tplg`)
- **ALSA UCM2 Configs (`/usr/share/alsa/ucm2/conf.d/sof-hda-dsp/`):** **PRESENT** (`sof-hda-dsp.conf`, `sof-skl_hda_card.conf`)

### E. `modprobe.d` Configuration
- Audited `/etc/modprobe.d/` and `/lib/modprobe.d/`: **100% stock Ubuntu defaults** (no blacklists or overrides disabling Intel analog audio). Note `options snd-usb-audio index=-2` prevents USB audio from taking slot 0, which is normal.

### F. PipeWire / WirePlumber & Audio Error Logs
- **In this sandboxed pass:** PipeWire/WirePlumber D-Bus runtime socket and `journalctl` / `dmesg` (`kernel.dmesg_restrict=1`) are **inaccessible** → marked **Unverified in sandbox**.
- *(Cross-reference from Phase 01 live session audit: PipeWire `1.6.2` and WirePlumber `0.5.13` were healthy, showing `Built-in Audio` and `USB Advanced Audio Device` as devices, with default sink/source routed to the C-Media USB adapter.)*

---

## 2. Root Cause Assessment (Fact-Based — No Guessing)

| Hypothesis | Status | Evidence |
| :--- | :--- | :--- |
| **Disabled PipeWire / WirePlumber profile** | ❌ **Ruled Out** | Absence starts below PipeWire — `hdaudioC0D0` does not exist in `/sys/bus/hdaudio/devices/` or ALSA |
| **Missing SOF firmware / UCM2** | ❌ **Ruled Out** | `sof-cml.ri`, `sof-cml.ldc`, `sof-hda-generic*.tplg`, and `sof-hda-dsp.conf` are all installed |
| **Custom `modprobe.d` blacklist** | ❌ **Ruled Out** | `/etc/modprobe.d/alsa-base.conf` and `blacklist.conf` are stock defaults |
| **USB audio dependency / workaround** | ✅ **Confirmed Present** | Working audio/mic currently depend entirely on the plugged-in C-Media USB adapter (`0d8c:025b`) |
| **Missing hardware detection / codec enumeration** | ⚠️ **Confirmed Symptom** | Only `hdaudioC0D2` (HDMI) enumerates on `00:1f.3`; `hdaudioC0D0` (analog) is missing |
| **Driver/DSP selection (`snd_hda_intel` vs `snd_sof_pci_intel_cnl`) OR hardware/BIOS fault** | ⏳ **Undetermined — Needs `dmesg` & BIOS check** | `dsp_driver=0` auto-selected `snd_hda_intel`. Cannot distinguish HDA probe failure vs BIOS disable vs failed/disconnected analog codec chip without kernel ring buffer logs |

---

## 3. Safe Read-Only Next Diagnostic Step *(Requires User Approval — No Changes Made)*

Run this read-only command in your regular terminal to inspect kernel probe logs:

```bash
sudo dmesg | grep -iE 'snd_hda|sof|hdaudio|codec|alc|conexant|00:1f\.3'
```

Also inspect:
1. **BIOS Setup:** Check whether Onboard Audio / HD Audio Controller is set to `Enabled`.
2. **Physical Test (optional):** Confirm whether the laptop's internal speakers or 3.5 mm jack work at all (e.g., from an Ubuntu Live USB or BIOS beep/menu). *(Because a C-Media USB audio dongle is already connected, a prior hardware codec/speaker issue is a real possibility.)*

**If and only if** `dmesg` shows an `snd_intel_dspcfg` / DMIC / SOF binding mismatch, a reversible one-line test (`/etc/modprobe.d/99-hellskitchen-audio.conf` testing `dsp_driver=3` for SOF or `dsp_driver=1` for legacy HDA) can be evaluated later — **never apply blindly**.
