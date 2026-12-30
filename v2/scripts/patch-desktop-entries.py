#!/usr/bin/env python3
"""Create non-destructive user-level .desktop overrides (~/.local/share/applications/)
preserving 100% of Exec=, Actions=, MimeType=, StartupWMClass=, Categories=, Keywords=.

Only patches Name= (short non-truncating labels) and Icon= (theme-resolved squircles).
Supports --dry-run (default) and --apply, recording every touched file in manifest.tsv
for exact rollback via v2/scripts/rollback.sh --scoped.
"""
from __future__ import annotations

import os
import re
import shutil
import sys
from pathlib import Path

# desktop_id -> (new_name_or_None, new_icon_or_None)
OVERRIDES: dict[str, tuple[str | None, str | None]] = {
    # Hardcoded abs-path Snaps / App / PWAs -> theme-resolved icons
    "firefox_firefox.desktop": (None, "firefox"),
    "snap-store_snap-store.desktop": (None, "snap-store"),
    "steam_steam.desktop": (None, "steam"),
    "firmware-updater_firmware-updater.desktop": ("Firmware", "hk-firmware"),
    "desktop-security-center_desktop-security-center.desktop": ("Security", "hk-security"),
    "antigravity-ide.desktop": (None, "antigravity-ide"),
    "brave-agimnkijcaahngcdmfeangaknmldooml-Default.desktop": (None, "hellskitchen-youtube"),
    # Missing / empty / mismatched icon names
    "telegram-desktop.desktop": ("Telegram", "telegram-desktop"),
    "org.localsend.localsend_app.desktop": (None, "localsend"),
    "prerex.desktop": (None, "hk-prerex"),
    "vprerex.desktop": (None, "hk-vprerex"),
    "texdoctk.desktop": (None, "hk-texdoctk"),
    "display-im7.q16.desktop": ("ImageMagick", "hk-imagemagick"),
    # Truncated >15-char labels -> concise clean labels (preserve real branding!)
    "brave-browser.desktop": ("Brave", None),
    "brave-hnpfjngllnobngcgfapefoaidbinmjnm-Default.desktop": ("WhatsApp", None),
    "org.gnome.baobab.desktop": ("Disk Usage", None),
    "org.gnome.seahorse.Application.desktop": ("Passwords", None),
    "com.mattjakeman.ExtensionManager.desktop": ("Extensions", None),
    "nm-connection-editor.desktop": ("Network", None),
    "org.freedesktop.IBus.Setup.desktop": ("IBus Prefs", None),
    "gnome-language-selector.desktop": ("Languages", None),
    "update-manager.desktop": ("Updates", None),
    "vlc.desktop": ("VLC", None),
}


def patch_desktop_text(text: str, new_name: str | None, new_icon: str | None) -> str:
    """Patch only Name= and Icon= inside [Desktop Entry], leaving all other sections/keys intact."""
    lines = text.splitlines(keepends=True)
    out: list[str] = []
    in_main = False
    wrote_icon = False
    wrote_name = False
    seen_main = False

    def flush_missing() -> None:
        nonlocal wrote_icon, wrote_name
        if new_icon is not None and not wrote_icon:
            out.append(f"Icon={new_icon}\n")
            wrote_icon = True
        if new_name is not None and not wrote_name:
            out.append(f"Name={new_name}\n")
            wrote_name = True

    for line in lines:
        stripped = line.strip()
        if stripped.startswith("[") and stripped.endswith("]"):
            if in_main:
                flush_missing()
            in_main = stripped == "[Desktop Entry]"
            if in_main:
                seen_main = True
            out.append(line)
            continue

        if in_main:
            if new_name is not None and re.match(r"^Name=", line):
                out.append(f"Name={new_name}\n")
                wrote_name = True
                continue
            if new_name is not None and re.match(r"^Name\[[^\]]+\]=", line):
                # Keep localized Name[...] untouched unless GNOME uses current locale (en)
                out.append(line)
                continue
            if new_icon is not None and re.match(r"^Icon=", line):
                out.append(f"Icon={new_icon}\n")
                wrote_icon = True
                continue
        out.append(line)

    if in_main and seen_main:
        flush_missing()
    return "".join(out)


def find_source(desktop_id: str, user_dir: Path) -> Path | None:
    for d in (
        user_dir,
        Path("/var/lib/snapd/desktop/applications"),
        Path("/usr/share/applications"),
    ):
        cand = d / desktop_id
        if cand.is_file():
            return cand
    return None


def main() -> None:
    args = sys.argv[1:]
    apply_mode = "--apply" in args
    manifest_path = None
    backup_dir = None
    for i, a in enumerate(args):
        if a == "--manifest" and i + 1 < len(args):
            manifest_path = Path(args[i + 1])
        elif a == "--backup-dir" and i + 1 < len(args):
            backup_dir = Path(args[i + 1])

    xdg_data = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share"))
    user_apps = xdg_data / "applications"
    if apply_mode:
        user_apps.mkdir(parents=True, exist_ok=True)

    existing_manifest = ""
    if manifest_path and manifest_path.is_file():
        existing_manifest = manifest_path.read_text(encoding="utf-8")

    changed = 0
    for desk_id, (new_name, new_icon) in OVERRIDES.items():
        src = find_source(desk_id, user_apps)
        if src is None:
            continue
        orig = src.read_text(encoding="utf-8", errors="replace")
        patched = patch_desktop_text(orig, new_name, new_icon)
        dst = user_apps / desk_id
        if dst.is_file() and dst.read_text(encoding="utf-8", errors="replace") == patched:
            continue

        action = "REPLACE" if dst.exists() or dst.is_symlink() else "CREATE"
        if not apply_mode:
            print(f"[DRY-RUN] {action}: {dst} (Name={new_name or 'keep'}, Icon={new_icon or 'keep'})")
            changed += 1
            continue

        # Record in manifest once before modifying
        if manifest_path is not None and f"\t{dst}\t" not in existing_manifest:
            manifest_path.parent.mkdir(parents=True, exist_ok=True)
            if dst.exists() or dst.is_symlink():
                if backup_dir is None:
                    raise SystemExit("--backup-dir required when --manifest is passed")
                rel = str(dst).lstrip("/")
                bak = backup_dir / rel
                bak.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(dst, bak)
                entry = f"REPLACED\t{dst}\t{bak}\n"
            else:
                entry = f"CREATED\t{dst}\t-\n"
            with manifest_path.open("a", encoding="utf-8") as mf:
                mf.write(entry)
            existing_manifest += entry

        tmp = user_apps / f".{desk_id}.tmp"
        tmp.write_text(patched, encoding="utf-8")
        os.chmod(tmp, 0o644)
        tmp.replace(dst)
        print(f"[OK] {dst} (Name={new_name or 'keep'}, Icon={new_icon or 'keep'})")
        changed += 1

    print(f"Desktop overrides {'applied' if apply_mode else 'previewed'}: {changed}")


if __name__ == "__main__":
    main()
