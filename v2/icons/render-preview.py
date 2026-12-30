#!/usr/bin/env python3
"""Render Dark & Light contact-sheet previews of HellsKitchen custom icons
alongside WhiteSur neighbor icons (Firefox, Nautilus, Obsidian, Steam, Brave, Telegram).
Uses ImageMagick (`magick`) + Pillow (PIL) for crisp anti-aliased RGBA rendering.
"""
from __future__ import annotations

import io
import subprocess
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

CUSTOM_ICONS = [
    ("hk-theme-toggle", "HK Theme"),
    ("hk-mode-premium", "HK Premium"),
    ("hk-mode-balanced", "HK Balanced"),
    ("hk-mode-performance", "HK Perf"),
    ("hk-config", "HK Config"),
    ("antigravity-app", "Antigravity"),
    ("antigravity-ide", "AG IDE"),
    ("chatgpt", "ChatGPT"),
    ("hellskitchen-facebook", "Facebook"),
    ("hellskitchen-gemini", "Gemini"),
    ("hellskitchen-whatsapp", "WhatsApp"),
    ("hellskitchen-youtube", "YouTube"),
    ("hk-firmware", "Firmware"),
    ("hk-security", "Security"),
    ("hk-imagemagick", "ImageMagick"),
    ("hk-prerex", "prerex"),
    ("hk-vprerex", "vprerex"),
    ("hk-texdoctk", "TeXdoctk"),
]

NEIGHBORS = [
    ("firefox", "Firefox (WS)"),
    ("org.gnome.Nautilus", "Files (WS)"),
    ("obsidian", "Obsidian (WS)"),
    ("steam", "Steam (WS)"),
    ("brave", "Brave (WS)"),
    ("telegram-desktop", "Telegram (WS)"),
]


def rasterize_svg(path: Path, size: int) -> Image.Image:
    out = subprocess.check_output(
        ["magick", "-background", "none", "-density", "256", str(path), "-resize", f"{size}x{size}", "png:-"],
        stderr=subprocess.DEVNULL,
    )
    return Image.open(io.BytesIO(out)).convert("RGBA")


def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    candidates = (
        ["/usr/share/fonts/truetype/inter/Inter-Bold.ttf", "/usr/share/fonts/opentype/inter/Inter-Bold.otf",
         "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]
        if bold else
        ["/usr/share/fonts/truetype/inter/Inter-Regular.ttf", "/usr/share/fonts/opentype/inter/Inter-Regular.otf",
         "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"]
    )
    for c in candidates:
        if Path(c).exists():
            return ImageFont.truetype(c, size)
    return ImageFont.load_default()


def render_sheet(mode: str, out_path: Path) -> None:
    dark = mode == "dark"
    v2_icons = Path(__file__).resolve().parent
    hk_dir = v2_icons / f"HellsKitchen-Icons-{'Dark' if dark else 'Light'}" / "apps" / "scalable"
    ws_dir = Path.home() / ".local/share/icons" / f"WhiteSur-{'dark' if dark else 'light'}" / "apps" / "scalable"

    cols = 6
    items = [(hk_dir / f"{k}.svg", lbl, True) for k, lbl in CUSTOM_ICONS] + [
        (ws_dir / f"{k}.svg", lbl, False) for k, lbl in NEIGHBORS
    ]
    rows = (len(items) + cols - 1) // cols
    cell_w, cell_h, icon_sz = 152, 148, 96
    pad, title_h = 28, 56
    w = pad * 2 + cols * cell_w
    h = pad * 2 + title_h + rows * cell_h

    # Smooth diagonal gradient background
    bg = Image.new("RGBA", (w, h))
    px = bg.load()
    for y in range(h):
        ty = y / max(1, h - 1)
        for x in range(w):
            t = 0.55 * (x / max(1, w - 1)) + 0.45 * ty
            if dark:
                px[x, y] = (int(12 + 12 * t), int(16 + 18 * t), int(24 + 28 * t), 255)
            else:
                px[x, y] = (int(235 - 30 * t), int(241 - 24 * t), int(250 - 14 * t), 255)

    draw = ImageDraw.Draw(bg, "RGBA")
    fg = (245, 245, 247, 255) if dark else (26, 30, 38, 255)
    sub = (168, 178, 196, 255) if dark else (79, 89, 105, 255)
    card = (255, 255, 255, 16) if dark else (255, 255, 255, 155)
    border = (255, 255, 255, 34) if dark else (20, 32, 54, 28)

    card_layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    cdraw = ImageDraw.Draw(card_layer)
    for i, (svg_path, label, is_custom) in enumerate(items):
        r, c = divmod(i, cols)
        cx = pad + c * cell_w
        cy = pad + title_h + r * cell_h
        cdraw.rounded_rectangle([cx + 6, cy + 6, cx + cell_w - 6, cy + cell_h - 6], radius=18, fill=card, outline=border, width=1)
    bg = Image.alpha_composite(bg, card_layer)
    draw = ImageDraw.Draw(bg)

    title_font = load_font(22, bold=True)
    lbl_font = load_font(13, bold=False)
    draw.text((pad, pad + 8), f"HellsKitchen OS 2.0 Icon System — {mode.title()} Preview (vs WhiteSur Neighbors)", fill=fg, font=title_font)

    for i, (svg_path, label, is_custom) in enumerate(items):
        r, c = divmod(i, cols)
        cx = pad + c * cell_w
        cy = pad + title_h + r * cell_h
        if svg_path.exists():
            icon_img = rasterize_svg(svg_path, icon_sz)
            bg.alpha_composite(icon_img, (int(cx + (cell_w - icon_sz) / 2), int(cy + 14)))
        bbox = draw.textbbox((0, 0), label, font=lbl_font)
        tw = bbox[2] - bbox[0]
        draw.text((cx + (cell_w - tw) / 2, cy + cell_h - 32), label, fill=(fg if is_custom else sub), font=lbl_font)

    bg.convert("RGB").save(out_path, format="PNG")
    print(f"Wrote {out_path} ({w}x{h})")


def main() -> None:
    out_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/tmp")
    out_dir.mkdir(parents=True, exist_ok=True)
    render_sheet("dark", out_dir / "hk-icons-preview-dark.png")
    render_sheet("light", out_dir / "hk-icons-preview-light.png")


if __name__ == "__main__":
    main()
