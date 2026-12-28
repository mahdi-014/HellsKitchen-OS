# Graphics Verification Report — Intel Comet Lake UHD GT2

**Verification Mode:** Read-only (APT metadata & sysfs/PCI inspection; nothing installed)  
**Sandbox Note:** `glxinfo`, `vulkaninfo`, and `vainfo` are not installed yet, so **live runtime 3D/Vulkan/VA-API execution tests are unverified**.

---

## 1. Verified Hardware & Kernel Driver Status

| Field | Verified Value |
| :--- | :--- |
| **PCI Address / Device** | `00:02.0` — Intel Corporation CometLake-U GT2 [UHD Graphics] `[8086:9b41]` (rev 02) |
| **Subsystem** | Clevo/Kapok Computer `[1558:40c1]` |
| **Kernel Driver** | **`i915`** (`Kernel driver in use: i915`; loaded, IRQ 146, 64-bit BARs 16M + 256M) |
| **DRI Device Nodes** | `/dev/dri/card1` (display) & `/dev/dri/renderD128` (compute/render node — **direct rendering available**) |
| **by-path Mapping** | `pci-0000:00:02.0-card -> ../card1`, `pci-0000:00:02.0-render -> ../renderD128` |
| **Connected Displays** | `eDP-1` (`CMN` 1080p @ 60.01/40.00 Hz) + `HDMI-A-2` (`HCS WDF13C22I` 1080p @ 60.00 Hz) |
| **`i915` Power Params** | `enable_fbc`, `enable_guc`, `enable_psr` — **Unverified** (permission denied without `sudo`) |

---

## 2. Installed Graphics Stack (Mesa / Vulkan / VA-API)

| Layer | Installed Packages | Version | Status |
| :--- | :--- | :--- | :--- |
| **OpenGL / DRI / Gallium** | `libgl1`, `libgl1-mesa-dri`, `libglx-mesa0`, `mesa-libgallium`, `libgles2`, `libglvnd0` | `26.2.4-1ubuntu1~26.04.1` (Mesa) | ✅ Installed |
| **Vulkan Runtime & Driver** | `libvulkan1` (`1.4.341.0-1`), `mesa-vulkan-drivers` (`26.2.4-1ubuntu1~26.04.1`) | Mesa ANV Intel Vulkan | ✅ Installed |
| **VA-API Library Layer** | `libva2`, `libva-drm2`, `libva-x11-2` | `2.23.0-1ubuntu1.1` | ✅ Installed |
| **Intel VA-API Media Driver** | **NONE installed** | — | ❌ **MISSING** |
| **Runtime Diagnostics** | `mesa-utils`, `vulkan-tools`, `vainfo` | — | Not installed |

> [!IMPORTANT]
> Because **no Intel VA-API backend driver** (`intel-media-va-driver-non-free` or `intel-media-va-driver`) is installed, `libva2` cannot offload H.264 / HEVC / VP9 video decode or encode to the Comet Lake Quick Sync media engine. Hardware video decoding is therefore **currently inactive/unavailable**.

---

## 3. APT Package Availability (Ubuntu 26.04 `resolute`)

| Package | Installed | Candidate Version | Repo / Component | Classification |
| :--- | :--- | :--- | :--- | :--- |
| **`intel-media-va-driver`** | `(none)` | `26.1.2+dfsg1-1` | `resolute/universe` | **Optional alternative** (FOSS-only; conflicts with `-non-free`) |
| **`intel-media-va-driver-non-free`** | `(none)` | `26.1.2+ds1-1` | `resolute/multiverse` | **REQUIRED (Recommended)** — full Intel `iHD` shaders/codecs (H.264, HEVC, VP9 encode+decode) |
| **`vainfo`** | `(none)` | `2.22.0+ds1-2build1` | `resolute/universe` | **Required (Verification)** — proves VA-API driver & codec profiles work |
| **`mesa-utils`** | `(none)` | `9.0.0-2build1` | `resolute/universe` | **Optional (Verification)** — provides `glxinfo` / `eglinfo` |
| **`vulkan-tools`** | `(none)` | `1.4.341.0+dfsg1-1` | `resolute/universe` | **Optional (Verification)** — provides `vulkaninfo` |
| `i965-va-driver` | `(none)` | `2.4.1+dfsg1-2build1` | `resolute/universe` | **Do NOT install** (legacy Gen4–Gen9 fallback; `iHD` is the correct driver for Comet Lake Gen9.5) |

*Note: `intel-media-va-driver` and `intel-media-va-driver-non-free` explicitly **conflict** (`Conflicts: intel-media-va-driver`). Install **only one** — `intel-media-va-driver-non-free` is strongly preferred for full Quick Sync codec support.*

---

## 4. Recommended Approval Commands (Phase 03 — NOT Run Yet)

```bash
# Install recommended full Intel VA-API media driver + diagnostic tools
sudo apt install -y intel-media-va-driver-non-free vainfo mesa-utils vulkan-tools

# Verify after install (no sudo needed)
vainfo
glxinfo -B
vulkaninfo --summary
```

**Expected `vainfo` Success Indicator:** `VA-API version`, `Driver version: Intel iHD driver for Intel(R) Gen Graphics - 26.1.2`, and `VAEntrypointVLD` decode entries for H.264, HEVC, and VP9.

**Rollback:**
```bash
sudo apt purge -y intel-media-va-driver-non-free vainfo mesa-utils vulkan-tools
```
