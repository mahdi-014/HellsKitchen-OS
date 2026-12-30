#!/usr/bin/env python3
"""Generate HellsKitchen-Icons-Dark and HellsKitchen-Icons-Light user icon themes.

100% pure SVG 1.1 compatible (hex colors + explicit fill-opacity / stroke-opacity /
stop-opacity — ZERO rgba() syntax so librsvg, GTK, GNOME Shell, Qt & ImageMagick
all render identically!).

Every custom SVG uses the exact WhiteSur/macOS squircle geometry (scaled 2x to 128x128):
  body: x=8, y=8, width=112, height=112, rx=26 (6.25% margin, 23.2% corner radius)
with subtle drop shadow, soft specular top highlight, and balanced centered iconography.

Usage: python3 v2/icons/generate-icons.py [output_root]
"""
from __future__ import annotations

import os
import sys
from pathlib import Path


def squircle_shell(
    uid: str,
    g_top: str,
    g_bot: str,
    rim_top_op: float = 0.30,
    rim_bot_op: float = 0.06,
    shadow_op: float = 0.24,
    sheen_op: float = 0.16,
) -> str:
    return f'''  <defs>
    <linearGradient id="{uid}-bg" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="{g_top}"/>
      <stop offset="100%" stop-color="{g_bot}"/>
    </linearGradient>
    <linearGradient id="{uid}-rim" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="{rim_top_op:.2f}"/>
      <stop offset="45%" stop-color="#FFFFFF" stop-opacity="0.06"/>
      <stop offset="100%" stop-color="#FFFFFF" stop-opacity="{rim_bot_op:.2f}"/>
    </linearGradient>
    <linearGradient id="{uid}-sheen" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#FFFFFF" stop-opacity="{sheen_op:.2f}"/>
      <stop offset="100%" stop-color="#FFFFFF" stop-opacity="0"/>
    </linearGradient>
    <clipPath id="{uid}-sq">
      <rect x="8" y="8" width="112" height="112" rx="26"/>
    </clipPath>
  </defs>
  <rect x="8" y="11" width="112" height="112" rx="26" fill="#000000" fill-opacity="{shadow_op * 0.65:.2f}"/>
  <rect x="8" y="9.5" width="112" height="112" rx="26" fill="#000000" fill-opacity="{shadow_op * 0.35:.2f}"/>
  <rect x="8" y="8" width="112" height="112" rx="26" fill="url(#{uid}-bg)"/>
  <path d="M 8 8 H 120 V 56 C 92 64 36 64 8 56 Z" fill="url(#{uid}-sheen)" clip-path="url(#{uid}-sq)"/>
  <rect x="8.75" y="8.75" width="110.5" height="110.5" rx="25.25" fill="none" stroke="url(#{uid}-rim)" stroke-width="1.5"/>'''


def wrap_svg(body: str) -> str:
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">\n{body}\n</svg>\n'


def build_icons(mode: str) -> dict[str, str]:
    dark = mode == "dark"
    icons: dict[str, str] = {}
    rim_l, rim_d = 0.85, 0.30
    sh = 0.34 if dark else 0.22

    # 1. hk-theme-toggle — Split obsidian/pearl sphere with sapphire ring
    icons["hk-theme-toggle"] = wrap_svg(
        squircle_shell(
            "th",
            "#1E2940" if dark else "#EFF4FC",
            "#0F1522" if dark else "#CDDDF3",
            rim_top_op=rim_d if dark else rim_l,
            shadow_op=sh,
            sheen_op=0.14 if dark else 0.42,
        )
        + '''
  <defs>
    <clipPath id="th-clip"><circle cx="64" cy="64" r="30"/></clipPath>
    <linearGradient id="th-sun" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#FFFFFF"/>
      <stop offset="100%" stop-color="#CBE1FF"/>
    </linearGradient>
    <linearGradient id="th-night" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#223252"/>
      <stop offset="100%" stop-color="#0D1422"/>
    </linearGradient>
  </defs>
  <circle cx="64" cy="64" r="33.5" fill="none" stroke="#64A8FF" stroke-width="2.5" stroke-opacity="0.78"/>
  <g clip-path="url(#th-clip)">
    <rect x="34" y="34" width="30" height="60" fill="url(#th-night)"/>
    <rect x="64" y="34" width="30" height="60" fill="url(#th-sun)"/>
    <path d="M 52 47 A 15 15 0 1 0 52 81 A 11.5 11.5 0 1 1 52 47 Z" fill="#9ECAFF"/>
    <circle cx="77" cy="64" r="7.5" fill="#3B82F6"/>
  </g>'''
    )

    # 2. hk-mode-premium — Faceted sapphire Liquid Glass diamond prism
    icons["hk-mode-premium"] = wrap_svg(
        squircle_shell(
            "pm",
            "#1F4287" if dark else "#4C8CFF",
            "#0D1D3E" if dark else "#1D4ED8",
            rim_top_op=0.52,
            shadow_op=sh,
            sheen_op=0.22,
        )
        + '''
  <defs>
    <linearGradient id="pm-l" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#E6F4FF"/>
      <stop offset="100%" stop-color="#64A8FF"/>
    </linearGradient>
    <linearGradient id="pm-r" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#9ECAFF"/>
      <stop offset="100%" stop-color="#2563EB"/>
    </linearGradient>
  </defs>
  <polygon points="44,38 84,38 98,56 64,96 30,56" fill="#FFFFFF" fill-opacity="0.14" stroke="#FFFFFF" stroke-opacity="0.72" stroke-width="2" stroke-linejoin="round"/>
  <polygon points="44,38 64,38 52,56 30,56" fill="url(#pm-l)" fill-opacity="0.92"/>
  <polygon points="64,38 84,38 98,56 76,56" fill="url(#pm-r)" fill-opacity="0.86"/>
  <polygon points="52,56 76,56 64,96" fill="#FFFFFF" fill-opacity="0.92"/>
  <polygon points="30,56 52,56 64,96" fill="#90C7FF" fill-opacity="0.78"/>
  <polygon points="76,56 98,56 64,96" fill="#4E96F5" fill-opacity="0.84"/>
  <circle cx="91" cy="34" r="3" fill="#FFFFFF"/>'''
    )

    # 3. hk-mode-balanced — Dual glass equilibrium sliders
    track = "#FFFFFF" if dark else "#1E293B"
    track_op = "0.18" if dark else "0.14"
    icons["hk-mode-balanced"] = wrap_svg(
        squircle_shell(
            "bl",
            "#1E2B42" if dark else "#F2F6FD",
            "#111827" if dark else "#D0DFF4",
            rim_top_op=rim_d if dark else rim_l,
            shadow_op=sh,
            sheen_op=0.14 if dark else 0.44,
        )
        + f'''
  <rect x="29" y="44" width="70" height="10" rx="5" fill="{track}" fill-opacity="{track_op}"/>
  <rect x="29" y="44" width="38" height="10" rx="5" fill="#64A8FF"/>
  <circle cx="66" cy="49" r="10.5" fill="#FFFFFF" stroke="#64A8FF" stroke-width="2.5"/>
  <rect x="29" y="74" width="70" height="10" rx="5" fill="{track}" fill-opacity="{track_op}"/>
  <rect x="29" y="74" width="24" height="10" rx="5" fill="#38BDF8"/>
  <circle cx="52" cy="79" r="10.5" fill="#FFFFFF" stroke="#38BDF8" stroke-width="2.5"/>'''
    )

    # 4. hk-mode-performance — Aerodynamic turbo bolt
    icons["hk-mode-performance"] = wrap_svg(
        squircle_shell(
            "pf",
            "#12404D" if dark else "#22B8E6",
            "#081C26" if dark else "#0369A1",
            rim_top_op=0.50,
            shadow_op=sh,
            sheen_op=0.20,
        )
        + '''
  <defs>
    <linearGradient id="pf-b" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#FFFFFF"/>
      <stop offset="48%" stop-color="#99F6E4"/>
      <stop offset="100%" stop-color="#38BDF8"/>
    </linearGradient>
  </defs>
  <path d="M 33 78 A 34 34 0 1 1 95 78" fill="none" stroke="#FFFFFF" stroke-opacity="0.26" stroke-width="5" stroke-linecap="round"/>
  <path d="M 69 29 L 42 66 H 62 L 56 99 L 86 60 H 65 Z" fill="url(#pf-b)" stroke="#FFFFFF" stroke-opacity="0.80" stroke-width="1.5" stroke-linejoin="round"/>'''
    )

    # 5. hk-config — Modular Liquid Glass hexagon utility icon
    icons["hk-config"] = wrap_svg(
        squircle_shell(
            "cf",
            "#242E42" if dark else "#F2F6FC",
            "#121824" if dark else "#CFDCF2",
            rim_top_op=rim_d if dark else rim_l,
            shadow_op=sh,
            sheen_op=0.14 if dark else 0.42,
        )
        + f'''
  <polygon points="64,30 93,47 93,81 64,98 35,81 35,47" fill="#64A8FF" fill-opacity="{"0.20" if dark else "0.18"}" stroke="#64A8FF" stroke-width="4" stroke-linejoin="round"/>
  <circle cx="64" cy="64" r="13" fill="none" stroke="{"#F5F5F7" if dark else "#1E293B"}" stroke-width="5"/>'''
    )

    # 6. antigravity-app — Obsidian/pearl glass squircle + crisp orbital A
    icons["antigravity-app"] = wrap_svg(
        squircle_shell(
            "aga",
            "#1E2538" if dark else "#F7F9FD",
            "#0C1018" if dark else "#D9E4F4",
            rim_top_op=rim_d if dark else rim_l,
            shadow_op=sh,
            sheen_op=0.16 if dark else 0.45,
        )
        + f'''
  <defs>
    <linearGradient id="aga-g" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="{"#FFFFFF" if dark else "#1E293B"}"/>
      <stop offset="100%" stop-color="#64A8FF"/>
    </linearGradient>
  </defs>
  <ellipse cx="64" cy="69" rx="35" ry="11" transform="rotate(-18 64 69)" fill="none" stroke="#64A8FF" stroke-width="3.2" stroke-opacity="0.88"/>
  <path d="M 64 29 L 91 93 H 78.5 L 71.8 76 H 56.2 L 49.5 93 H 37 Z M 64 47 L 59.5 66 H 68.5 Z" fill="url(#aga-g)"/>'''
    )

    # 7. antigravity-ide — Sapphire squircle + A + crisp code brackets
    icons["antigravity-ide"] = wrap_svg(
        squircle_shell(
            "agi",
            "#223C70" if dark else "#3B82F6",
            "#0E1B36" if dark else "#1D4ED8",
            rim_top_op=0.46,
            shadow_op=sh,
            sheen_op=0.20,
        )
        + '''
  <path d="M 41 47 L 25 64 L 41 81" fill="none" stroke="#BDE0FF" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 87 47 L 103 64 L 87 81" fill="none" stroke="#BDE0FF" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 64 36 L 82.5 90 H 72.5 L 68.2 76 H 59.8 L 55.5 90 H 45.5 Z M 64 51 L 60.5 67 H 67.5 Z" fill="#FFFFFF"/>'''
    )

    # 8. chatgpt — Obsidian / soft pearl-mint squircle + 6-loop rosette
    icons["chatgpt"] = wrap_svg(
        squircle_shell(
            "gpt",
            "#1E292B" if dark else "#F5FBF8",
            "#0D1314" if dark else "#D6EBE2",
            rim_top_op=rim_d if dark else rim_l,
            shadow_op=sh,
            sheen_op=0.14 if dark else 0.44,
        )
        + f'''
  <g transform="translate(64 64)" fill="none" stroke="{"#F5F5F7" if dark else "#0F766E"}" stroke-width="4.2" stroke-linejoin="round">
    <rect x="-12" y="-30" width="24" height="36" rx="12" transform="rotate(0)"/>
    <rect x="-12" y="-30" width="24" height="36" rx="12" transform="rotate(60)"/>
    <rect x="-12" y="-30" width="24" height="36" rx="12" transform="rotate(120)"/>
    <rect x="-12" y="-30" width="24" height="36" rx="12" transform="rotate(180)"/>
    <rect x="-12" y="-30" width="24" height="36" rx="12" transform="rotate(240)"/>
    <rect x="-12" y="-30" width="24" height="36" rx="12" transform="rotate(300)"/>
  </g>
  <circle cx="64" cy="64" r="7.5" fill="{"#10B981" if dark else "#14B8A6"}"/>'''
    )

    # 9. hellskitchen-facebook — Unified #0866FF squircle with clipped bottom f
    icons["hellskitchen-facebook"] = wrap_svg(
        squircle_shell("fb", "#2184FF", "#0654D4", rim_top_op=0.44, shadow_op=sh, sheen_op=0.22)
        + '''
  <path d="M 76 122 V 73 H 89 L 91 58.5 H 76 V 49.5 C 76 45.2 77.7 42 83.6 42 H 91 V 29 C 89.6 28.8 85 28.4 79.8 28.4 C 68.8 28.4 61.5 35.1 61.5 47.4 V 58.5 H 49 V 73 H 61.5 V 122 Z" fill="#FFFFFF" clip-path="url(#fb-sq)"/>'''
    )

    # 10. hellskitchen-gemini — Deep obsidian / pearl squircle + luminous 4-point Gemini star
    icons["hellskitchen-gemini"] = wrap_svg(
        squircle_shell(
            "gm",
            "#1B2236" if dark else "#F7F9FE",
            "#0B0E17" if dark else "#DDE7F8",
            rim_top_op=rim_d if dark else rim_l,
            shadow_op=sh,
            sheen_op=0.14 if dark else 0.45,
        )
        + '''
  <defs>
    <linearGradient id="gm-s" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#38BDF8"/>
      <stop offset="48%" stop-color="#64A8FF"/>
      <stop offset="100%" stop-color="#A855F7"/>
    </linearGradient>
  </defs>
  <path d="M 64 25 C 66.2 47.5 80.5 61.8 103 64 C 80.5 66.2 66.2 80.5 64 103 C 61.8 80.5 47.5 66.2 25 64 C 47.5 61.8 61.8 47.5 64 25 Z" fill="url(#gm-s)"/>
  <path d="M 64 39 C 65.2 51.5 73.8 60 87 64 C 73.8 68 65.2 76.5 64 89 C 62.8 76.5 54.2 68 41 64 C 54.2 60 62.8 51.5 64 39 Z" fill="#FFFFFF" fill-opacity="0.30"/>'''
    )

    # 11. hellskitchen-whatsapp — Vibrant emerald squircle + crisp speech/phone mark
    icons["hellskitchen-whatsapp"] = wrap_svg(
        squircle_shell("wa", "#3CE378", "#12A06F", rim_top_op=0.44, shadow_op=sh, sheen_op=0.22)
        + '''
  <path d="M 64 31 A 32 32 0 0 0 36.2 79.8 L 31 96 L 47.7 91.0 A 32 32 0 1 0 64 31 Z" fill="none" stroke="#FFFFFF" stroke-width="6.5" stroke-linejoin="round"/>
  <path d="M 52 48 C 50 48 48 50 48 53 C 48 63 59 75 72 79 C 75 80 78 78 79 76 L 80 72 L 73 68 L 69 72 C 64 70 59 65 57 60 L 61 56 L 57 48 Z" fill="#FFFFFF"/>'''
    )

    # 12. hellskitchen-youtube — Vibrant crimson squircle + crisp centered play emblem
    icons["hellskitchen-youtube"] = wrap_svg(
        squircle_shell("yt", "#FF2E4D", "#C80025", rim_top_op=0.42, shadow_op=sh, sheen_op=0.22)
        + '''
  <rect x="27" y="38" width="74" height="52" rx="16" fill="#FFFFFF"/>
  <polygon points="56,51 56,77 79,64" fill="#E6002C" stroke="#E6002C" stroke-width="2" stroke-linejoin="round"/>'''
    )

    # 13. hk-firmware — Slate-sapphire squircle + microchip + update arrow
    icons["hk-firmware"] = wrap_svg(
        squircle_shell(
            "fw",
            "#2E456B" if dark else "#5680B8",
            "#15233B" if dark else "#2F4E7C",
            rim_top_op=0.42,
            shadow_op=sh,
            sheen_op=0.18,
        )
        + '''
  <rect x="40" y="40" width="48" height="48" rx="11" fill="#FFFFFF" fill-opacity="0.14" stroke="#E6F0FF" stroke-width="4"/>
  <g stroke="#9ECAFF" stroke-width="4" stroke-linecap="round">
    <line x1="52" y1="29" x2="52" y2="39"/><line x1="64" y1="29" x2="64" y2="39"/><line x1="76" y1="29" x2="76" y2="39"/>
    <line x1="52" y1="89" x2="52" y2="99"/><line x1="64" y1="89" x2="64" y2="99"/><line x1="76" y1="89" x2="76" y2="99"/>
    <line x1="29" y1="52" x2="39" y2="52"/><line x1="29" y1="64" x2="39" y2="64"/><line x1="29" y1="76" x2="39" y2="76"/>
    <line x1="89" y1="52" x2="99" y2="52"/><line x1="89" y1="64" x2="99" y2="64"/><line x1="89" y1="76" x2="99" y2="76"/>
  </g>
  <path d="M 64 75 V 53 M 54 62 L 64 52 L 74 62" fill="none" stroke="#FFFFFF" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>'''
    )

    # 14. hk-security — Indigo-sapphire squircle + glass shield + checkmark
    icons["hk-security"] = wrap_svg(
        squircle_shell(
            "sc",
            "#304688" if dark else "#6366F1",
            "#151F42" if dark else "#312E81",
            rim_top_op=0.46,
            shadow_op=sh,
            sheen_op=0.20,
        )
        + '''
  <path d="M 64 28 L 93 40 V 64 C 93 81 80 93 64 100 C 48 93 35 81 35 64 V 40 Z" fill="#FFFFFF" fill-opacity="0.16" stroke="#FFFFFF" stroke-width="4" stroke-linejoin="round"/>
  <path d="M 52 64 L 61 73 L 78 54" fill="none" stroke="#93C5FD" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>'''
    )

    # 15. hk-imagemagick — Violet-sapphire squircle + magic wand & sparkles
    icons["hk-imagemagick"] = wrap_svg(
        squircle_shell(
            "im",
            "#4A2E80" if dark else "#8B5CF6",
            "#1C1338" if dark else "#4C1D95",
            rim_top_op=0.46,
            shadow_op=sh,
            sheen_op=0.20,
        )
        + '''
  <line x1="36" y1="92" x2="80" y2="48" stroke="#FFFFFF" stroke-width="9" stroke-linecap="round"/>
  <line x1="70" y1="58" x2="80" y2="48" stroke="#C4B5FD" stroke-width="9" stroke-linecap="round"/>
  <path d="M 88 30 L 90.5 38 L 98.5 40.5 L 90.5 43 L 88 51 L 85.5 43 L 77.5 40.5 L 85.5 38 Z" fill="#FDE68A"/>
  <path d="M 52 30 L 53.5 35 L 58.5 36.5 L 53.5 38 L 52 43 L 50.5 38 L 45.5 36.5 L 50.5 35 Z" fill="#E0E7FF"/>'''
    )

    # 16. hk-prerex — Teal-slate squircle + DAG prerequisite graph
    icons["hk-prerex"] = wrap_svg(
        squircle_shell(
            "px",
            "#1E4954" if dark else "#14B8A6",
            "#0F252C" if dark else "#115E59",
            rim_top_op=0.44,
            shadow_op=sh,
            sheen_op=0.18,
        )
        + '''
  <g stroke="#99F6E4" stroke-width="4.5" stroke-linecap="round">
    <line x1="42" y1="44" x2="64" y2="82"/>
    <line x1="86" y1="44" x2="64" y2="82"/>
    <line x1="42" y1="44" x2="86" y2="44"/>
  </g>
  <circle cx="42" cy="44" r="10" fill="#FFFFFF"/>
  <circle cx="86" cy="44" r="10" fill="#FFFFFF"/>
  <circle cx="64" cy="82" r="11" fill="#5EEAD4"/>'''
    )

    # 17. hk-vprerex — Teal-sapphire squircle + graph inside preview window
    icons["hk-vprerex"] = wrap_svg(
        squircle_shell(
            "vx",
            "#224666" if dark else "#0EA5E9",
            "#102436" if dark else "#0C4A6E",
            rim_top_op=0.44,
            shadow_op=sh,
            sheen_op=0.18,
        )
        + '''
  <rect x="29" y="34" width="70" height="60" rx="12" fill="#FFFFFF" fill-opacity="0.14" stroke="#E0F2FE" stroke-width="3.5"/>
  <line x1="46" y1="53" x2="64" y2="75" stroke="#7DD3FC" stroke-width="4" stroke-linecap="round"/>
  <line x1="82" y1="53" x2="64" y2="75" stroke="#7DD3FC" stroke-width="4" stroke-linecap="round"/>
  <circle cx="46" cy="53" r="7" fill="#FFFFFF"/>
  <circle cx="82" cy="53" r="7" fill="#FFFFFF"/>
  <circle cx="64" cy="75" r="8" fill="#38BDF8"/>'''
    )

    # 18. hk-texdoctk — Amber-slate squircle + clean TeX doc book
    icons["hk-texdoctk"] = wrap_svg(
        squircle_shell(
            "tx",
            "#5C4024" if dark else "#F59E0B",
            "#2B1E11" if dark else "#B45309",
            rim_top_op=0.46,
            shadow_op=sh,
            sheen_op=0.20,
        )
        + '''
  <rect x="36" y="29" width="56" height="70" rx="10" fill="#FFFFFF" fill-opacity="0.94"/>
  <line x1="48" y1="29" x2="48" y2="99" stroke="#F59E0B" stroke-width="3"/>
  <text x="70" y="76" font-family="serif" font-weight="bold" font-size="38" text-anchor="middle" fill="#1F2937">T</text>'''
    )

    return icons


def write_theme(root: Path, theme_name: str, display_name: str, inherits: str, mode: str) -> None:
    theme_dir = root / theme_name
    apps_dir = theme_dir / "apps" / "scalable"
    apps_dir.mkdir(parents=True, exist_ok=True)

    index_text = f"""[Icon Theme]
Name={display_name}
Comment=HellsKitchen OS 2.0 Unified Liquid Glass Icon System ({mode.title()})
Inherits={inherits}
Example=folder
Directories=apps/scalable

[apps/scalable]
Context=Applications
Size=128
MinSize=16
MaxSize=512
Type=Scalable
"""
    (theme_dir / "index.theme").write_text(index_text, encoding="utf-8")

    icons = build_icons(mode)
    for name, svg in icons.items():
        (apps_dir / f"{name}.svg").write_text(svg, encoding="utf-8")

    aliases = {
        "display-im7.q16": "hk-imagemagick",
        "vprerex": "hk-vprerex",
        "prerex": "hk-prerex",
        "texdoctk": "hk-texdoctk",
    }
    for link_name, target in aliases.items():
        link = apps_dir / f"{link_name}.svg"
        target_file = apps_dir / f"{target}.svg"
        if target_file.exists():
            if link.is_symlink() or link.exists():
                link.unlink()
            os.symlink(f"{target}.svg", link)


def main() -> None:
    out_root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent
    write_theme(
        out_root,
        "HellsKitchen-Icons-Dark",
        "HellsKitchen Icons Dark",
        "WhiteSur-dark,Papirus-Dark,hicolor",
        "dark",
    )
    write_theme(
        out_root,
        "HellsKitchen-Icons-Light",
        "HellsKitchen Icons Light",
        "WhiteSur-light,WhiteSur,Papirus-Light,hicolor",
        "light",
    )
    print(f"Generated pure SVG 1.1 HellsKitchen-Icons-Dark & Light in {out_root}")


if __name__ == "__main__":
    main()
