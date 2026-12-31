#!/usr/bin/env python3
"""Generate original 4K (3840x2160) Classy Sculptural Silk Wallpapers.

Uses NumPy + Pillow for mathematically smooth anti-banded layered ribbons,
soft directional studio shadows, delicate ridge highlights, and subtle fine grain.

Outputs (keeps existing filenames for 100% switcher & script compatibility):
  - hellskitchen-obsidian-glass-4k.png  (Dark: Midnight Charcoal + Sapphire Rim)
  - hellskitchen-frosted-pearl-4k.png   (Light: Soft Warm Mist / Dove Grey — easy on eyes!)
"""
from __future__ import annotations

import sys
from pathlib import Path
import numpy as np
from PIL import Image

W, H = 3840, 2160
RW, RH = 1920, 1080  # Render at crisp 1080p float64-style precision, Lanczos -> 4K + grain


def smoothstep(edge0: float, edge1: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - edge0) / (edge1 - edge0 + 1e-12), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def make_silk_wallpaper(dark: bool, seed: int) -> Image.Image:
    rng = np.random.default_rng(seed)
    x = np.linspace(0.0, 1.0, RW, dtype=np.float32)[None, :]
    y = np.linspace(0.0, 1.0, RH, dtype=np.float32)[:, None]

    if dark:
        # Deep rich charcoal-midnight canvas (never flat pure black)
        bg_tl = np.array([15, 19, 27], dtype=np.float32)     # #0F131B
        bg_br = np.array([29, 36, 49], dtype=np.float32)     # #1D2431
        accent_glow = np.array([92, 148, 232], dtype=np.float32)
        glow_str = 0.14
        layers = [
            # (base_y, slope, amp1, freq1, ph1, amp2, freq2, ph2, color_top, color_bot, shadow_a, rim_rgb, rim_a)
            (0.24, -0.14, 0.055, 1.15, 0.4, 0.018, 2.3, 1.1, [24, 30, 42], [17, 22, 31], 0.34, [112, 168, 255], 0.16),
            (0.39, -0.18, 0.068, 1.05, 1.3, 0.022, 2.1, 0.2, [31, 38, 52], [20, 25, 35], 0.38, [120, 174, 255], 0.22),
            (0.55, -0.21, 0.072, 0.95, 2.4, 0.024, 1.9, 2.0, [22, 28, 39], [14, 18, 26], 0.42, [104, 160, 248], 0.26),
            (0.70, -0.16, 0.062, 1.25, 3.6, 0.020, 2.4, 0.7, [34, 42, 57], [19, 23, 32], 0.44, [140, 186, 255], 0.22),
            (0.84, -0.12, 0.048, 1.10, 4.9, 0.016, 2.2, 1.8, [21, 26, 35], [12, 15, 21], 0.46, [108, 162, 240], 0.18),
        ]
        vignette_str = 0.28
        grain_sigma = 1.6
    else:
        # Soft warm-mist / cool-linen palette — ZERO harsh pure white glare!
        bg_tl = np.array([204, 211, 222], dtype=np.float32)  # #CCD3DE
        bg_br = np.array([224, 228, 235], dtype=np.float32)  # #E0E4EB
        accent_glow = np.array([96, 134, 198], dtype=np.float32)
        glow_str = 0.10
        layers = [
            (0.24, -0.14, 0.055, 1.15, 0.4, 0.018, 2.3, 1.1, [214, 220, 230], [198, 206, 219], 0.13, [242, 245, 250], 0.55),
            (0.39, -0.18, 0.068, 1.05, 1.3, 0.022, 2.1, 0.2, [202, 210, 224], [186, 196, 212], 0.15, [240, 244, 249], 0.58),
            (0.55, -0.21, 0.072, 0.95, 2.4, 0.024, 1.9, 2.0, [218, 223, 231], [200, 207, 220], 0.16, [245, 247, 251], 0.62),
            (0.70, -0.16, 0.062, 1.25, 3.6, 0.020, 2.4, 0.7, [196, 205, 220], [180, 191, 209], 0.17, [238, 242, 248], 0.55),
            (0.84, -0.12, 0.048, 1.10, 4.9, 0.016, 2.2, 1.8, [210, 216, 226], [191, 199, 214], 0.18, [242, 245, 249], 0.50),
        ]
        vignette_str = 0.08
        grain_sigma = 1.4

    # Base diagonal gradient
    t_bg = np.clip(0.58 * x + 0.42 * y, 0.0, 1.0)[..., None]
    img = bg_tl[None, None, :] * (1.0 - t_bg) + bg_br[None, None, :] * t_bg

    # Soft studio key-light glow (upper-left-center)
    dist2 = ((x - 0.30) / 0.55) ** 2 + ((y - 0.24) / 0.58) ** 2
    glow = np.exp(-dist2 * 1.45)[..., None] * glow_str
    img = img * (1.0 - glow) + accent_glow[None, None, :] * glow

    # Secondary gentle ambient orb (lower-right)
    dist2_b = ((x - 0.80) / 0.48) ** 2 + ((y - 0.76) / 0.52) ** 2
    glow_b = np.exp(-dist2_b * 1.8)[..., None] * (glow_str * 0.55)
    img = img * (1.0 - glow_b) + accent_glow[None, None, :] * glow_b

    # Render layered sculptural silk folds
    for base_y, slope, a1, f1, p1, a2, f2, p2, c_top, c_bot, sh_a, rim_rgb, rim_a in layers:
        curve = (
            base_y
            + slope * (x - 0.5)
            + a1 * np.sin(2.0 * np.pi * f1 * x + p1)
            + a2 * np.cos(2.0 * np.pi * f2 * x + p2)
        )
        d = y - curve  # >0 is below ridge (inside layer)

        # Soft ambient occlusion shadow cast just ABOVE the ridge
        shadow = np.exp(-np.clip(-d, 0.0, 1.0) / 0.042) * (d <= 0.0) * sh_a
        img *= (1.0 - shadow[..., None])

        # Layer body fill with smooth vertical lighting gradient
        fill_mask = smoothstep(-0.0012, 0.0012, d)[..., None]
        depth_t = smoothstep(0.0, 0.34, d)[..., None]
        ct = np.array(c_top, dtype=np.float32)[None, None, :]
        cb = np.array(c_bot, dtype=np.float32)[None, None, :]
        layer_col = ct * (1.0 - depth_t) + cb * depth_t

        # Subtle sheen band just inside the ridge
        sheen = np.exp(-np.clip(d, 0.0, 1.0) / 0.065) * (d >= 0.0) * (0.20 if dark else 0.24)
        rim = np.array(rim_rgb, dtype=np.float32)[None, None, :]
        layer_col = layer_col * (1.0 - sheen[..., None] * 0.25) + rim * (sheen[..., None] * 0.25)

        img = img * (1.0 - fill_mask) + layer_col * fill_mask

        # Crisp whisper-thin rim highlight right along the curved crest
        crest = np.exp(-((d - 0.0008) / 0.0022) ** 2)[..., None] * rim_a
        # Modulate rim gently along x for natural studio falloff
        x_fall = (0.35 + 0.65 * np.exp(-((x - 0.48) / 0.42) ** 2))[..., None]
        img = img * (1.0 - crest * x_fall) + rim * (crest * x_fall)

    # Subtle radial vignette for depth & calm framing around panel/dock
    vig_d2 = ((x - 0.5) / 0.72) ** 2 + ((y - 0.5) / 0.72) ** 2
    vig = (1.0 - vignette_str * np.clip(vig_d2, 0.0, 1.0))[..., None]
    img *= vig

    # Upscale smoothly to native 4K (3840x2160)
    up = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), mode="RGB").resize(
        (W, H), Image.Resampling.LANCZOS
    )

    # Fine tactile film grain directly at 4K (zero banding!)
    arr = np.asarray(up, dtype=np.float32)
    noise = rng.normal(0.0, grain_sigma, (H, W, 1)).astype(np.float32)
    arr = np.clip(arr + noise, 0, 255).astype(np.uint8)
    return Image.fromarray(arr, mode="RGB")


def main() -> None:
    out_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent
    out_dir.mkdir(parents=True, exist_ok=True)

    dark_path = out_dir / "hellskitchen-obsidian-glass-4k.png"
    light_path = out_dir / "hellskitchen-frosted-pearl-4k.png"

    make_silk_wallpaper(dark=True, seed=202612).save(dark_path, "PNG", compress_level=6)
    print(f"Saved {dark_path} ({W}x{H})")
    make_silk_wallpaper(dark=False, seed=202613).save(light_path, "PNG", compress_level=6)
    print(f"Saved {light_path} ({W}x{H})")


if __name__ == "__main__":
    main()
