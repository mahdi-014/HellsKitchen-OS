#!/usr/bin/env python3
"""Generate original 4K (3840x2160) Liquid Glass wallpapers for HellsKitchen OS 2.0.

Synthesizes two completely original procedural images (zero stock/external assets):
  - hellskitchen-obsidian-glass-4k.png      (Obsidian Glass — Dark mode)
  - hellskitchen-frosted-pearl-4k.png (Frosted Pearl — Light mode)

Usage: python3 v2/wallpapers/generate-wallpapers.py [output_dir]
"""
from __future__ import annotations

import sys
from pathlib import Path
import numpy as np
from PIL import Image


def smoothstep(edge0: float, edge1: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def ridge(dist: np.ndarray, width: float) -> np.ndarray:
    return np.exp(-((dist / width) ** 2))


def render_obsidian_glass(width: int = 3840, height: int = 2160) -> Image.Image:
    w, h = width // 2, height // 2
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    x = xx / float(w)
    y = yy / float(h)

    # Deep obsidian charcoal base with subtle cool blue depth
    c0 = np.array([7.0, 9.0, 14.0], dtype=np.float32)
    c1 = np.array([18.0, 24.0, 38.0], dtype=np.float32)
    diag = np.clip(0.55 * x + 0.45 * (1.0 - y), 0.0, 1.0)
    img = c0 + (c1 - c0) * (diag ** 1.15)[..., None]

    # Volumetric ambient blooms behind glass layers
    g1 = np.exp(-(((x - 0.72) / 0.34) ** 2 + ((y - 0.30) / 0.36) ** 2))
    g2 = np.exp(-(((x - 0.22) / 0.34) ** 2 + ((y - 0.74) / 0.38) ** 2))
    g3 = np.exp(-(((x - 0.52) / 0.44) ** 2 + ((y - 0.52) / 0.28) ** 2))
    img += g1[..., None] * np.array([20.0, 56.0, 118.0], dtype=np.float32) * 0.72
    img += g2[..., None] * np.array([14.0, 38.0, 82.0], dtype=np.float32) * 0.62
    img += g3[..., None] * np.array([18.0, 34.0, 62.0], dtype=np.float32) * 0.40

    # Broad translucent curved glass sheet (lower sweep)
    c_a = 0.64 - 0.16 * np.sin(x * 3.05 + 0.45) - 0.055 * np.cos(x * 5.8 - 0.9)
    d_a = y - c_a
    sheet_a = smoothstep(-0.004, 0.20, d_a) * (1.0 - smoothstep(0.28, 0.62, d_a))
    caustic_a = ridge(d_a - 0.022, 0.032)
    rim_a = ridge(d_a, 0.0032)
    glow_a = ridge(d_a, 0.016)
    img += sheet_a[..., None] * np.array([22.0, 44.0, 84.0], dtype=np.float32) * 0.62
    img += caustic_a[..., None] * np.array([46.0, 96.0, 178.0], dtype=np.float32) * 0.42
    img += glow_a[..., None] * np.array([76.0, 148.0, 245.0], dtype=np.float32) * 0.34
    img += rim_a[..., None] * np.array([188.0, 222.0, 255.0], dtype=np.float32) * 0.76

    # Sculpted diagonal lens fold (center-right depth)
    u_b = (x - 0.56) * 0.86 + (y - 0.46) * 0.51
    c_b = 0.45 + 0.14 * np.sin(x * 2.45 - 0.55) - 0.09 * (x - 0.5)
    d_b = y - c_b
    fade_b = np.exp(-((u_b / 0.55) ** 2))
    sheet_b = smoothstep(-0.28, -0.01, d_b) * (1.0 - smoothstep(0.004, 0.08, d_b)) * fade_b
    caustic_b = ridge(d_b + 0.018, 0.024) * fade_b
    rim_b = ridge(d_b, 0.0026) * fade_b
    img += sheet_b[..., None] * np.array([28.0, 58.0, 112.0], dtype=np.float32) * 0.54
    img += caustic_b[..., None] * np.array([74.0, 142.0, 238.0], dtype=np.float32) * 0.32
    img += rim_b[..., None] * np.array([218.0, 236.0, 255.0], dtype=np.float32) * 0.68

    # Delicate upper glass horizon for top-bar blur texture
    c_c = 0.25 + 0.12 * np.cos(x * 2.55 + 0.35) + 0.04 * np.sin(x * 5.0)
    d_c = y - c_c
    band_c = smoothstep(-0.20, 0.0, d_c) * (1.0 - smoothstep(0.0, 0.15, d_c))
    rim_c = ridge(d_c, 0.0030) * (0.40 + 0.60 * np.exp(-(((x - 0.40) / 0.32) ** 2)))
    img += band_c[..., None] * np.array([22.0, 44.0, 78.0], dtype=np.float32) * 0.34
    img += rim_c[..., None] * np.array([150.0, 200.0, 255.0], dtype=np.float32) * 0.46

    # Floating optical glass ring arc (right quadrant)
    r_arc = np.sqrt(((x - 0.79) * 1.40) ** 2 + ((y - 0.70) * 1.0) ** 2)
    arc_body = smoothstep(0.30, 0.46, r_arc) * (1.0 - smoothstep(0.47, 0.62, r_arc))
    arc_rim = ridge(r_arc - 0.465, 0.0028) * smoothstep(0.18, 0.90, x)
    arc_glow = ridge(r_arc - 0.465, 0.015) * smoothstep(0.18, 0.90, x)
    img += arc_body[..., None] * np.array([28.0, 66.0, 132.0], dtype=np.float32) * 0.30
    img += arc_glow[..., None] * np.array([82.0, 152.0, 248.0], dtype=np.float32) * 0.24
    img += arc_rim[..., None] * np.array([164.0, 210.0, 255.0], dtype=np.float32) * 0.56

    # Gentle edge vignette
    vign = np.sqrt(((x - 0.5) * 1.15) ** 2 + ((y - 0.5) * 1.10) ** 2)
    img *= (1.0 - 0.24 * smoothstep(0.36, 1.05, vign))[..., None]

    rng = np.random.default_rng(20261230)
    img = np.clip(img + rng.uniform(-0.65, 0.65, img.shape).astype(np.float32), 0.0, 255.0)
    base = Image.fromarray(img.astype(np.uint8), mode="RGB")
    return base.resize((width, height), resample=Image.Resampling.LANCZOS)


def render_frosted_pearl(width: int = 3840, height: int = 2160) -> Image.Image:
    w, h = width // 2, height // 2
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    x = xx / float(w)
    y = yy / float(h)

    # Richer Frosted Pearl & Glacier slate canvas so white glass pills read distinctly
    c0 = np.array([228.0, 236.0, 248.0], dtype=np.float32)
    c1 = np.array([186.0, 206.0, 236.0], dtype=np.float32)
    diag = np.clip(0.50 * x + 0.50 * y, 0.0, 1.0)
    img = c0 + (c1 - c0) * (diag ** 1.05)[..., None]

    # Ambient cool sapphire & alabaster volumetric glows
    g1 = np.exp(-(((x - 0.74) / 0.34) ** 2 + ((y - 0.28) / 0.38) ** 2))
    g2 = np.exp(-(((x - 0.22) / 0.36) ** 2 + ((y - 0.74) / 0.40) ** 2))
    g3 = np.exp(-(((x - 0.48) / 0.42) ** 2 + ((y - 0.48) / 0.34) ** 2))
    img = img * (1.0 - 0.34 * g1[..., None]) + np.array([118.0, 174.0, 252.0], dtype=np.float32) * (0.34 * g1[..., None])
    img = img * (1.0 - 0.28 * g2[..., None]) + np.array([142.0, 182.0, 238.0], dtype=np.float32) * (0.28 * g2[..., None])
    img = img * (1.0 - 0.24 * g3[..., None]) + np.array([248.0, 251.0, 255.0], dtype=np.float32) * (0.24 * g3[..., None])

    # Layer 1 — Sculpted translucent glass sweep
    c_a = 0.64 - 0.16 * np.sin(x * 3.05 + 0.45) - 0.055 * np.cos(x * 5.8 - 0.9)
    d_a = y - c_a
    sheet_a = smoothstep(-0.004, 0.20, d_a) * (1.0 - smoothstep(0.28, 0.62, d_a))
    depth_a = ridge(d_a - 0.036, 0.065)
    rim_a = ridge(d_a, 0.0030)
    img = img * (1.0 - 0.32 * sheet_a[..., None]) + np.array([150.0, 188.0, 240.0], dtype=np.float32) * (0.32 * sheet_a[..., None])
    img = img * (1.0 - 0.28 * depth_a[..., None]) + np.array([96.0, 152.0, 236.0], dtype=np.float32) * (0.28 * depth_a[..., None])
    img += rim_a[..., None] * np.array([255.0, 255.0, 255.0], dtype=np.float32) * 0.36

    # Layer 2 — Crisp alabaster lens fold
    u_b = (x - 0.56) * 0.86 + (y - 0.46) * 0.51
    c_b = 0.45 + 0.14 * np.sin(x * 2.45 - 0.55) - 0.09 * (x - 0.5)
    d_b = y - c_b
    fade_b = np.exp(-((u_b / 0.55) ** 2))
    sheet_b = smoothstep(-0.26, -0.01, d_b) * (1.0 - smoothstep(0.004, 0.08, d_b)) * fade_b
    shadow_b = ridge(d_b - 0.020, 0.028) * fade_b
    rim_b = ridge(d_b, 0.0026) * fade_b
    img = img * (1.0 - 0.22 * shadow_b[..., None]) + np.array([86.0, 138.0, 218.0], dtype=np.float32) * (0.22 * shadow_b[..., None])
    img = img * (1.0 - 0.34 * sheet_b[..., None]) + np.array([248.0, 251.0, 255.0], dtype=np.float32) * (0.34 * sheet_b[..., None])
    img += rim_b[..., None] * np.array([255.0, 255.0, 255.0], dtype=np.float32) * 0.40

    # Layer 3 — Upper glass horizon
    c_c = 0.25 + 0.12 * np.cos(x * 2.55 + 0.35) + 0.04 * np.sin(x * 5.0)
    d_c = y - c_c
    band_c = smoothstep(-0.20, 0.0, d_c) * (1.0 - smoothstep(0.0, 0.15, d_c))
    rim_c = ridge(d_c, 0.0028)
    img = img * (1.0 - 0.24 * band_c[..., None]) + np.array([128.0, 174.0, 238.0], dtype=np.float32) * (0.24 * band_c[..., None])
    img += rim_c[..., None] * np.array([255.0, 255.0, 255.0], dtype=np.float32) * 0.30

    # Layer 4 — Floating sapphire glass arc
    r_arc = np.sqrt(((x - 0.79) * 1.40) ** 2 + ((y - 0.70) * 1.0) ** 2)
    arc_body = smoothstep(0.30, 0.46, r_arc) * (1.0 - smoothstep(0.47, 0.62, r_arc))
    arc_rim = ridge(r_arc - 0.465, 0.0028) * smoothstep(0.18, 0.90, x)
    img = img * (1.0 - 0.28 * arc_body[..., None]) + np.array([98.0, 158.0, 244.0], dtype=np.float32) * (0.28 * arc_body[..., None])
    img += arc_rim[..., None] * np.array([255.0, 255.0, 255.0], dtype=np.float32) * 0.34

    rng = np.random.default_rng(20261231)
    img = np.clip(img + rng.uniform(-0.5, 0.5, img.shape).astype(np.float32), 0.0, 255.0)
    base = Image.fromarray(img.astype(np.uint8), mode="RGB")
    return base.resize((width, height), resample=Image.Resampling.LANCZOS)


def main() -> None:
    out_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent
    out_dir.mkdir(parents=True, exist_ok=True)

    dark_path = out_dir / "hellskitchen-obsidian-glass-4k.png"
    light_path = out_dir / "hellskitchen-frosted-pearl-4k.png"

    print(f"Generating {dark_path} (3840x2160)...")
    render_obsidian_glass().save(dark_path, format="PNG", compress_level=6)
    print(f"  -> {dark_path.stat().st_size / (1024*1024):.2f} MiB")

    print(f"Generating {light_path} (3840x2160)...")
    render_frosted_pearl().save(light_path, format="PNG", compress_level=6)
    print(f"  -> {light_path.stat().st_size / (1024*1024):.2f} MiB")


if __name__ == "__main__":
    main()
