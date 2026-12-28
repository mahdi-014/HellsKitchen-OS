#!/usr/bin/env bash
# HellsKitchen OS — Phase 20B Self-Contained Portable Configuration Backup
# Default: read-only preview. Explicit --apply required to write archive.
#
# STRICT PRIVACY & SAFETY:
#   - Explicit ALLOWLIST ONLY — zero full $HOME, full ~/.config, or unrestricted dconf dumps.
#   - Excludes SSH/GPG keys, browser profiles, cookies, keyrings, history, .env, tokens, projects.
#   - Sanitizes Git config; strips auth URLs & credentials.
#   - Self-contained: bundles recovery/, active 20-*.sh scripts, required docs & START-HERE.md
#     so the extracted archive runs --audit, --dry-run, and --verify standalone!
#   - Restricted permissions: backup dir 0700, archive & checksum 0600.
#   - Stores hardware/monitors.xml separately (never auto-restored on other hardware!).
#   - Never overwrites existing backups. NEVER runs as root/sudo.
#
# Usage:
#   ./scripts/20-backup.sh [--dry-run | --apply]
set -euo pipefail

DO_APPLY=0
for arg in "$@"; do
  case "${arg}" in
    --apply)   DO_APPLY=1 ;;
    --dry-run) DO_APPLY=0 ;;
    -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Run as your NORMAL user (NOT root/sudo)." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
STAGE_NAME="portable-${STAMP}"
STAGE_DIR="${BACKUP_ROOT}/${STAGE_NAME}"
ARCHIVE="${BACKUP_ROOT}/${STAGE_NAME}.tar.gz"

if [[ -e "${STAGE_DIR}" || -e "${ARCHIVE}" ]]; then
  echo "ERROR: Backup target already exists (refusing to overwrite): ${STAGE_DIR}" >&2
  exit 1
fi

echo "=== HellsKitchen OS Phase 20B Self-Contained Portable Backup ==="
echo "Mode   : $([[ "${DO_APPLY}" -eq 1 ]] && echo 'APPLY (create verified 0700/0600 archive)' || echo 'DRY-RUN (read-only preview)')"
echo "User   : ${USER:-$(id -un)} | Home: ${HOME}"
echo "Target : ${ARCHIVE}"

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo ""
  echo "Will bundle (allowlist ONLY):"
  echo "  - Live wallpaper resolved from picture-uri-dark/picture-uri/\$HOME/.config/background (supports extensionless images!)"
  echo "  - Managed Zsh (hellskitchen.zsh + portable managed .zshrc block), starship.toml, Ptyxis palette"
  echo "  - Git sanitized config + gitignore_global + project gitignore templates"
  echo "  - Nautilus bookmarks, managed custom icons, AI prompts, non-obsolete launchers"
  echo "  - Targeted dconf exports (incl. background, screensaver, shell-favorites, shell-keybindings, gtk-filechooser)"
  echo "  - Brave PWA recovery metadata (inventories/brave-pwas.json — zero profiles/cookies/IDs)"
  echo "  - Self-contained recovery/ toolkit + active scripts/20-*.sh + docs/ + START-HERE.md"
  echo "  - Hardware-specific hardware/monitors.xml (marked non-portable!)"
  echo "  - Machine-readable inventories (manual APT, full dpkg, snaps, extensions, third-party repos)"
  exit 0
fi

mkdir -p "${STAGE_DIR}"/{configs,assets/wallpapers,hardware,inventories,dconf,recovery,scripts,docs}
chmod 700 "${STAGE_DIR}"

copy_if() {
  local src="$1" dst="$2"
  [[ -e "${src}" ]] || return 0
  mkdir -p "$(dirname "${dst}")"
  if [[ -d "${src}" ]]; then
    cp -a "${src}/." "${dst}/"
  else
    cp -a "${src}" "${dst}"
  fi
}

# Detect whether running inside an extracted portable archive (has manifest.json) vs original repo
IN_PORTABLE_ARCHIVE=0
[[ -f "${REPO_ROOT}/manifest.json" ]] && IN_PORTABLE_ARCHIVE=1

# Track exact source of each captured component in manifest.json (never silently disguise fallbacks!)
SRC_LOG="${STAGE_DIR}/configs/_config-sources.json"
record_src() {
  local key="$1" kind="$2" src="$3"
  python3 - "${SRC_LOG}" "${key}" "${kind}" "${src}" <<'PY'
import json, os, sys
p, k, kind, src = sys.argv[1:]
d = json.load(open(p)) if os.path.isfile(p) else {}
d[k] = {"source_kind": kind, "relative_or_user_path": src}
json.dump(d, open(p, "w"), indent=2)
PY
}

# 1. Resolve & copy live wallpaper (supports extensionless $HOME/.config/background!)
WALLPAPER_META="$(IN_PORTABLE_ARCHIVE="${IN_PORTABLE_ARCHIVE}" python3 - "${STAGE_DIR}/assets/wallpapers" "${REPO_ROOT}/wallpapers" "${REPO_ROOT}/assets/wallpapers" <<'PY'
import json, os, shutil, subprocess, sys, urllib.parse

out_dir, repo_wp, arch_wp = sys.argv[1], sys.argv[2], sys.argv[3]
in_arch = os.environ.get("IN_PORTABLE_ARCHIVE") == "1"
home = os.path.expanduser("~")
cands = []

if os.environ.get("DBUS_SESSION_BUS_ADDRESS"):
    for k in ("picture-uri-dark", "picture-uri"):
        try:
            v = subprocess.check_output(["gsettings", "get", "org.gnome.desktop.background", k], text=True).strip().strip("'")
            if v.startswith("file://"):
                cands.append(("live-gsettings-" + k, urllib.parse.unquote(v[7:])))
        except Exception:
            pass
# Live user custom background path
cands.append(("live-home-background", os.path.join(home, ".config/background")))
# Restored portable background directory
restored_bg = os.path.join(home, ".local/share/backgrounds/hellskitchen")
if os.path.isdir(restored_bg):
    for fn in sorted(os.listdir(restored_bg)):
        fp = os.path.join(restored_bg, fn)
        if os.path.isfile(fp):
            cands.append(("live-restored-background", fp))
# Repo wallpapers dir
if os.path.isdir(repo_wp):
    for fn in sorted(os.listdir(repo_wp)):
        fp = os.path.join(repo_wp, fn)
        if os.path.isfile(fp):
            cands.append(("repo-wallpapers", fp))
# Bundled portable archive fallback ONLY when explicitly running inside extracted archive
if in_arch and os.path.isdir(arch_wp):
    for fn in sorted(os.listdir(arch_wp)):
        fp = os.path.join(arch_wp, fn)
        if os.path.isfile(fp):
            cands.append(("archive-bundled", fp))

def detect_ext(path):
    head = open(path, "rb").read(32)
    if head.startswith(b"\x89PNG\r\n\x1a\n"):
        return "png"
    if head.startswith(b"\xff\xd8\xff"):
        return "jpg"
    if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
        return "webp"
    if b"<svg" in head.lower() or b"<?xml" in head.lower():
        return "svg"
    return None

# Respect explicit test hook if caller provided HELLSKITCHEN_WALLPAPER_SRC
env_src = os.environ.get("HELLSKITCHEN_WALLPAPER_SRC")
if env_src and os.path.isfile(env_src):
    cands.insert(0, ("env-src", env_src))

chosen = None
for src_kind, p in cands:
    if os.path.isfile(p) and os.path.getsize(p) >= 64:
        ext = detect_ext(p)
        if ext:
            dst_name = f"wallpaper.{ext}"
            dst_path = os.path.join(out_dir, dst_name)
            shutil.copy2(p, dst_path)
            os.chmod(dst_path, 0o644)
            chosen = {"source_kind": src_kind, "format": ext, "relative_asset": f"assets/wallpapers/{dst_name}", "size_bytes": os.path.getsize(dst_path)}
            break

print(json.dumps(chosen) if chosen else "null")
PY
)"
if [[ "${WALLPAPER_META}" != "null" ]]; then
  echo "  [OK] Wallpaper captured: ${WALLPAPER_META}"
else
  echo "  [WARN] No readable local wallpaper asset found (checked picture-uri-dark, picture-uri, ~/.config/background)."
fi

# 2. Allowlisted managed user configs (explicit live -> repo -> archive-bundled source tracking!)
copy_if "${HOME}/.config/gtk-3.0/bookmarks"                "${STAGE_DIR}/configs/bookmarks"
[[ -f "${HOME}/.config/gtk-3.0/bookmarks" ]] && record_src "bookmarks" "live-home" ".config/gtk-3.0/bookmarks"

# Zsh managed config (live -> repo -> archive-bundled only if inside extracted archive!)
if [[ -f "${HOME}/.config/hellskitchen/hellskitchen.zsh" ]]; then
  copy_if "${HOME}/.config/hellskitchen/hellskitchen.zsh"  "${STAGE_DIR}/configs/hellskitchen.zsh"
  record_src "hellskitchen.zsh" "live-home" ".config/hellskitchen/hellskitchen.zsh"
elif [[ -f "${REPO_ROOT}/configs/zsh/hellskitchen.zsh" ]]; then
  copy_if "${REPO_ROOT}/configs/zsh/hellskitchen.zsh"      "${STAGE_DIR}/configs/hellskitchen.zsh"
  record_src "hellskitchen.zsh" "repo-config" "configs/zsh/hellskitchen.zsh"
elif [[ "${IN_PORTABLE_ARCHIVE}" -eq 1 && -f "${REPO_ROOT}/configs/hellskitchen.zsh" ]]; then
  copy_if "${REPO_ROOT}/configs/hellskitchen.zsh"          "${STAGE_DIR}/configs/hellskitchen.zsh"
  record_src "hellskitchen.zsh" "archive-bundled" "configs/hellskitchen.zsh"
fi
# Portable managed .zshrc block (ZERO unrestricted ~/.zshrc content!)
cat > "${STAGE_DIR}/configs/zshrc-managed-block.zsh" <<'EOF'
# >>> HellsKitchen OS Managed Zsh Block (Portable) >>>
[[ -f "${HOME}/.config/hellskitchen/hellskitchen.zsh" ]] && source "${HOME}/.config/hellskitchen/hellskitchen.zsh"
# <<< HellsKitchen OS Managed Zsh Block <<<
EOF

# Starship (live -> repo -> archive-bundled)
if [[ -f "${HOME}/.config/starship.toml" ]]; then
  copy_if "${HOME}/.config/starship.toml"                  "${STAGE_DIR}/configs/starship.toml"
  record_src "starship.toml" "live-home" ".config/starship.toml"
elif [[ -f "${REPO_ROOT}/configs/starship/starship.toml" ]]; then
  copy_if "${REPO_ROOT}/configs/starship/starship.toml"    "${STAGE_DIR}/configs/starship.toml"
  record_src "starship.toml" "repo-config" "configs/starship/starship.toml"
elif [[ "${IN_PORTABLE_ARCHIVE}" -eq 1 && -f "${REPO_ROOT}/configs/starship.toml" ]]; then
  copy_if "${REPO_ROOT}/configs/starship.toml"             "${STAGE_DIR}/configs/starship.toml"
  record_src "starship.toml" "archive-bundled" "configs/starship.toml"
fi

# Ptyxis palette (live -> repo -> archive-bundled)
if [[ -d "${HOME}/.local/share/org.gnome.Ptyxis/palettes" ]]; then
  copy_if "${HOME}/.local/share/org.gnome.Ptyxis/palettes" "${STAGE_DIR}/configs/ptyxis-palettes"
  record_src "ptyxis-palette" "live-home" ".local/share/org.gnome.Ptyxis/palettes"
fi
if [[ ! -f "${STAGE_DIR}/configs/ptyxis-palettes/hellskitchen-graphite.palette" ]]; then
  if [[ -f "${REPO_ROOT}/configs/ptyxis/hellskitchen-graphite.palette" ]]; then
    copy_if "${REPO_ROOT}/configs/ptyxis/hellskitchen-graphite.palette" "${STAGE_DIR}/configs/ptyxis-palettes/hellskitchen-graphite.palette"
    record_src "ptyxis-palette" "repo-config" "configs/ptyxis/hellskitchen-graphite.palette"
  elif [[ "${IN_PORTABLE_ARCHIVE}" -eq 1 && -f "${REPO_ROOT}/configs/ptyxis-palettes/hellskitchen-graphite.palette" ]]; then
    copy_if "${REPO_ROOT}/configs/ptyxis-palettes/hellskitchen-graphite.palette" "${STAGE_DIR}/configs/ptyxis-palettes/hellskitchen-graphite.palette"
    record_src "ptyxis-palette" "archive-bundled" "configs/ptyxis-palettes/hellskitchen-graphite.palette"
  fi
fi

# Git non-secret ignore + project templates (check both repo & restored home)
if [[ -f "${REPO_ROOT}/configs/git/gitignore_global" ]]; then
  copy_if "${REPO_ROOT}/configs/git/gitignore_global"      "${STAGE_DIR}/configs/git/gitignore_global"
elif [[ -f "${HOME}/.config/git/ignore" ]]; then
  copy_if "${HOME}/.config/git/ignore"                     "${STAGE_DIR}/configs/git/gitignore_global"
fi
if [[ -d "${REPO_ROOT}/configs/git/templates" ]]; then
  copy_if "${REPO_ROOT}/configs/git/templates"             "${STAGE_DIR}/configs/git/templates"
elif [[ -d "${HOME}/.config/hellskitchen/git-templates" ]]; then
  copy_if "${HOME}/.config/hellskitchen/git-templates"     "${STAGE_DIR}/configs/git/templates"
fi

# AI Prompts & Managed Custom Icons
copy_if "${HOME}/AI-Workspace/Prompts"                     "${STAGE_DIR}/configs/ai-prompts"
if [[ ! -d "${STAGE_DIR}/configs/ai-prompts" || -z "$(ls -A "${STAGE_DIR}/configs/ai-prompts" 2>/dev/null || true)" ]]; then
  if [[ -d "${REPO_ROOT}/configs/ai-workspace/Prompts" ]]; then
    copy_if "${REPO_ROOT}/configs/ai-workspace/Prompts"    "${STAGE_DIR}/configs/ai-prompts"
  elif [[ "${IN_PORTABLE_ARCHIVE}" -eq 1 && -d "${REPO_ROOT}/configs/ai-prompts" ]]; then
    copy_if "${REPO_ROOT}/configs/ai-prompts"              "${STAGE_DIR}/configs/ai-prompts"
  fi
fi
for id in hellskitchen-whatsapp hellskitchen-gemini; do
  for ext in svg png; do
    sub="scalable"; [[ "${ext}" == "png" ]] && sub="256x256"
    f="${HOME}/.local/share/icons/hicolor/${sub}/apps/${id}.${ext}"
    [[ -f "${f}" ]] && copy_if "${f}" "${STAGE_DIR}/configs/icons/${sub}/apps/${id}.${ext}"
  done
done

# Active non-obsolete user launchers ONLY (do NOT include obsolete URL-mode hellskitchen-{whatsapp,gemini}.desktop!)
for df in antigravity-ide.desktop telegram-desktop.desktop; do
  f="${HOME}/.local/share/applications/${df}"
  [[ -f "${f}" ]] && copy_if "${f}" "${STAGE_DIR}/configs/launchers/${df}"
done

# Hardware-specific monitor config (SEPARATED — never auto-restored!)
copy_if "${HOME}/.config/monitors.xml" "${STAGE_DIR}/hardware/monitors.xml"

# 3. Sanitized Git config
if [[ -f "${HOME}/.gitconfig" ]]; then
  python3 - "${HOME}/.gitconfig" "${STAGE_DIR}/configs/gitconfig.sanitized" <<'PY'
import re, sys
out = []
skip_cred = False
for line in open(sys.argv[1], encoding="utf-8", errors="replace"):
    s = line.strip().lower()
    if s.startswith("["):
        skip_cred = ("credential" in s or "insteadof" in s)
        if not skip_cred:
            out.append(line)
        continue
    if skip_cred:
        continue
    if re.match(r"^\s*(email|signingkey|token|password|helper)\s*=", line, re.I):
        out.append(f"# [REDACTED by HellsKitchen 20-backup.sh] {line.split('=',1)[0].strip()}\n")
        continue
    line = re.sub(r"https?://[^@\s/]+@", "https://[REDACTED]@", line)
    out.append(line)
open(sys.argv[2], "w", encoding="utf-8").writelines(out)
PY
fi

# 4. Targeted dconf exports + PyGI Gio.Settings override accounting (ZERO unrestricted full dumps!)
DCONF_STATUS_JSON="${STAGE_DIR}/dconf/_export-status.json"
if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && command -v dconf >/dev/null 2>&1; then
  mkdir -p "${STAGE_DIR}/dconf/effective"
  STAGE_DIR="${STAGE_DIR}" DCONF_STATUS_JSON="${DCONF_STATUS_JSON}" python3 - <<'PY'
import json, os, subprocess
from gi.repository import Gio

stage = os.environ["STAGE_DIR"]
status_path = os.environ["DCONF_STATUS_JSON"]
schema_src = Gio.SettingsSchemaSource.get_default()

# (export_name, dconf_path, gsettings_schema_id_or_None)
TARGETS = [
    ("background",        "/org/gnome/desktop/background/",             "org.gnome.desktop.background"),
    ("screensaver",       "/org/gnome/desktop/screensaver/",            "org.gnome.desktop.screensaver"),
    ("interface",         "/org/gnome/desktop/interface/",              "org.gnome.desktop.interface"),
    ("wm-preferences",    "/org/gnome/desktop/wm/preferences/",         "org.gnome.desktop.wm.preferences"),
    ("wm-keybindings",    "/org/gnome/desktop/wm/keybindings/",         "org.gnome.desktop.wm.keybindings"),
    ("mutter",            "/org/gnome/mutter/",                         "org.gnome.mutter"),
    ("dash-to-dock",      "/org/gnome/shell/extensions/dash-to-dock/",  "org.gnome.shell.extensions.dash-to-dock"),
    ("blur-my-shell",     "/org/gnome/shell/extensions/blur-my-shell/", None),
    ("tiling-assistant",  "/org/gnome/shell/extensions/tiling-assistant/", "org.gnome.shell.extensions.tiling-assistant"),
    ("app-folders",       "/org/gnome/desktop/app-folders/",            "org.gnome.desktop.app-folders"),
    ("shell-keybindings", "/org/gnome/shell/keybindings/",              "org.gnome.shell.keybindings"),
    ("media-keys",        "/org/gnome/settings-daemon/plugins/media-keys/", "org.gnome.settings-daemon.plugins.media-keys"),
    ("peripherals",       "/org/gnome/desktop/peripherals/",            None),
    ("input-sources",     "/org/gnome/desktop/input-sources/",          "org.gnome.desktop.input-sources"),
    ("nautilus",          "/org/gnome/nautilus/",                       None),
    ("ptyxis",            "/org/gnome/Ptyxis/",                         None),
    ("gtk4-filechooser",  "/org/gtk/gtk4/settings/file-chooser/",       "org.gtk.gtk4.Settings.FileChooser"),
    ("gtk3-filechooser",  "/org/gtk/settings/file-chooser/",            "org.gtk.Settings.FileChooser"),
]

# Also map prefix-based sub-schemas for accurate override counting (e.g. peripherals, nautilus)
SUB_SCHEMAS = {
    "peripherals": ["org.gnome.desktop.peripherals.touchpad", "org.gnome.desktop.peripherals.mouse"],
    "nautilus":    ["org.gnome.nautilus.preferences", "org.gnome.nautilus.list-view", "org.gnome.nautilus.icon-view"],
}

results = {}
for name, dpath, schema_id in TARGETS:
    ini_path = os.path.join(stage, "dconf", f"{name}.ini")
    eff_path = os.path.join(stage, "dconf", "effective", f"{name}.json")
    rec = {
        "dconf_path": dpath,
        "schema_id": schema_id,
        "schema_exists": False,
        "dconf_export_ok": False,
        "dconf_exit_code": None,
        "explicit_override_count": 0,
        "effective_key_count": 0,
        "defaults_only": False,
        "ini_size_bytes": 0,
        "effective_ref_file": None,
    }

    # 1. Inspect schema & user overrides via Gio.Settings.get_user_value
    effective = {}
    schemas_to_check = [schema_id] if schema_id else SUB_SCHEMAS.get(name, [])
    found_any = False
    for sid in schemas_to_check:
        sc = schema_src.lookup(sid, True) if schema_src else None
        if sc is None:
            continue
        found_any = True
        try:
            gs = Gio.Settings.new(sid)
            for k in sorted(sc.list_keys()):
                rec["effective_key_count"] += 1
                uv = gs.get_user_value(k)
                if uv is not None:
                    rec["explicit_override_count"] += 1
                effective[f"{sid}.{k}"] = gs.get_value(k).print_(False)
        except Exception:
            pass
    # Relocatable/extension schemas without direct lookup (blur-my-shell, ptyxis)
    if not schemas_to_check:
        rec["schema_exists"] = None  # unknown/relocatable — verify strictly via dconf exit code
    else:
        rec["schema_exists"] = found_any

    # 2. Run dconf dump and check REAL exit status (never swallow errors!)
    proc = subprocess.run(["dconf", "dump", dpath], text=True, capture_output=True)
    rec["dconf_exit_code"] = proc.returncode
    rec["dconf_export_ok"] = (proc.returncode == 0)
    if proc.returncode == 0:
        with open(ini_path, "w", encoding="utf-8") as fh:
            fh.write(proc.stdout)
        rec["ini_size_bytes"] = os.path.getsize(ini_path)
    else:
        rec["error"] = proc.stderr.strip()[:200]

    # 3. Write effective reference JSON (NEVER auto-restored over target defaults!)
    if effective:
        with open(eff_path, "w", encoding="utf-8") as fh:
            json.dump({"schema_id": schema_id or schemas_to_check, "reference_only": True, "values": effective}, fh, indent=2)
        rec["effective_ref_file"] = f"dconf/effective/{name}.json"

    # 4. Determine defaults_only honestly
    if rec["schema_exists"] is True and rec["dconf_export_ok"] and rec["explicit_override_count"] == 0:
        rec["defaults_only"] = True

    # 5. Consistency guard: user overrides exist yet dconf dump came back empty -> abort loudly!
    if rec["dconf_export_ok"] and rec["explicit_override_count"] > 0 and rec["ini_size_bytes"] == 0:
        # Note: some nested/sub-schema overrides live under subpaths; flag specifically for direct non-nested schemas
        if schema_id is not None:
            raise SystemExit(f"ERROR: {name} has {rec['explicit_override_count']} explicit user override(s) but dconf dump '{dpath}' returned 0 bytes!")

    results[name] = rec

# Targeted GNOME Shell favorites / picker layout / enabled extensions (NO full /org/gnome/shell/ dump!)
fav_proc = subprocess.run(["gsettings", "get", "org.gnome.shell", "favorite-apps"], text=True, capture_output=True)
pick_proc = subprocess.run(["gsettings", "get", "org.gnome.shell", "app-picker-layout"], text=True, capture_output=True)
ext_proc = subprocess.run(["gnome-extensions", "list", "--enabled"], text=True, capture_output=True)
fav_ini = os.path.join(stage, "dconf", "shell-favorites.ini")
if fav_proc.returncode == 0 and pick_proc.returncode == 0:
    enabled_list = [l.strip() for l in ext_proc.stdout.splitlines() if l.strip()] if ext_proc.returncode == 0 else []
    with open(fav_ini, "w", encoding="utf-8") as fh:
        fh.write("[/]\n")
        fh.write(f"favorite-apps={fav_proc.stdout.strip()}\n")
        fh.write(f"app-picker-layout={pick_proc.stdout.strip()}\n")
        fh.write(f"enabled-extensions={enabled_list}\n")
    results["shell-favorites"] = {
        "dconf_path": "/org/gnome/shell/",
        "schema_id": "org.gnome.shell",
        "schema_exists": True,
        "dconf_export_ok": True,
        "dconf_exit_code": 0,
        "explicit_override_count": 1,
        "effective_key_count": 3,
        "defaults_only": False,
        "ini_size_bytes": os.path.getsize(fav_ini),
        "effective_ref_file": None,
    }
else:
    results["shell-favorites"] = {
        "dconf_path": "/org/gnome/shell/",
        "schema_id": "org.gnome.shell",
        "schema_exists": False,
        "dconf_export_ok": False,
        "dconf_exit_code": fav_proc.returncode or pick_proc.returncode,
        "explicit_override_count": 0,
        "effective_key_count": 0,
        "defaults_only": False,
        "ini_size_bytes": 0,
        "effective_ref_file": None,
    }

with open(status_path, "w", encoding="utf-8") as fh:
    json.dump(results, fh, indent=2)
print(f"  [OK] Exported {len(results)} targeted dconf entries with Gio.Settings override accounting.")
PY
fi

# 5. Native Brave PWA Recovery Metadata (NO browser profiles, cookies, or hardcoded IDs!)
cat > "${STAGE_DIR}/inventories/brave-pwas.json" <<'EOF'
{
  "note": "Reinstall natively inside Brave after logging in; dynamically rediscover generated desktop IDs via scripts/19-webapp-integration.sh.",
  "pwas": [
    {
      "name": "Gemini",
      "url": "https://gemini.google.com/",
      "managed_icon": "hellskitchen-gemini",
      "shortcut": "<Super><Shift>g",
      "dock_pinned": true,
      "folder": null
    },
    {
      "name": "WhatsApp",
      "url": "https://web.whatsapp.com/",
      "managed_icon": "hellskitchen-whatsapp",
      "shortcut": "<Super><Shift>w",
      "dock_pinned": false,
      "folder": "Communication"
    }
  ]
}
EOF

# 6. Machine-readable software inventories
apt-mark showmanual 2>/dev/null | sort > "${STAGE_DIR}/inventories/apt-manual.txt" || true
dpkg-query -W -f='${Package}\t${Version}\t${Architecture}\n' 2>/dev/null | sort > "${STAGE_DIR}/inventories/dpkg-reference-all.tsv" || true
ls -1 /etc/apt/sources.list.d/ 2>/dev/null > "${STAGE_DIR}/inventories/apt-sources-list.txt" || true
[[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && command -v gnome-extensions >/dev/null 2>&1 && \
  gnome-extensions list --enabled 2>/dev/null | sort > "${STAGE_DIR}/inventories/gnome-extensions-enabled.txt" || true
[[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && command -v snap >/dev/null 2>&1 && \
  snap list --all 2>/dev/null > "${STAGE_DIR}/inventories/snap-list.txt" || \
  ls -1 /var/lib/snapd/snaps/*.snap 2>/dev/null > "${STAGE_DIR}/inventories/snap-files.txt" || true

# 7. Self-Contained Recovery Toolkit, Approved Helper Scripts & Docs
copy_if "${REPO_ROOT}/recovery" "${STAGE_DIR}/recovery"
for sc in 20-backup.sh 20-backup-verify.sh 20-recovery-audit.sh; do
  copy_if "${REPO_ROOT}/scripts/${sc}" "${STAGE_DIR}/scripts/${sc}"
done
for doc in BACKUP_GUIDE.md FRESH_INSTALL_GUIDE.md DISASTER_RECOVERY.md \
           PRIVATE_DATA_BACKUP.md EXTERNAL_BACKUP_GUIDE.md MAINTENANCE_GUIDE.md \
           FINAL_CONFIGURATION.md; do
  copy_if "${REPO_ROOT}/docs/${doc}" "${STAGE_DIR}/docs/${doc}"
done
copy_if "${REPO_ROOT}/README.md" "${STAGE_DIR}/README.md"
copy_if "${REPO_ROOT}/recovery/START-HERE.md" "${STAGE_DIR}/START-HERE.md"

# 8. Manifest with full metadata
STAGE_DIR="${STAGE_DIR}" STAMP="${STAMP}" WALLPAPER_META="${WALLPAPER_META}" python3 - <<'PY'
import json, os, platform
stage = os.environ["STAGE_DIR"]
os_rel = {}
if os.path.isfile("/etc/os-release"):
    for l in open("/etc/os-release"):
        if "=" in l:
            k, v = l.strip().split("=", 1)
            os_rel[k] = v.strip('"')
wp_meta = json.loads(os.environ["WALLPAPER_META"])
dconf_status_path = os.path.join(stage, "dconf/_export-status.json")
dconf_exports = {}
if os.path.isfile(dconf_status_path):
    dconf_exports = json.load(open(dconf_status_path, encoding="utf-8"))
    os.remove(dconf_status_path)
src_log_path = os.path.join(stage, "configs/_config-sources.json")
config_sources = {}
if os.path.isfile(src_log_path):
    config_sources = json.load(open(src_log_path, encoding="utf-8"))
    os.remove(src_log_path)
manifest = {
    "schema_version": 3,
    "project": "HellsKitchen OS",
    "self_contained_toolkit": True,
    "offline_software_installer": False,
    "backup_timestamp": os.environ["STAMP"],
    "source_os": os_rel.get("PRETTY_NAME", "unknown"),
    "source_kernel": platform.release(),
    "architecture": platform.machine(),
    "credentials_included": False,
    "hardware_specific_files": ["hardware/monitors.xml"],
    "wallpaper": wp_meta,
    "config_sources": config_sources,
    "dconf_exports": dconf_exports,
    "contains_monitors_xml": os.path.isfile(os.path.join(stage, "hardware/monitors.xml")),
    "manual_reauth_required": [
        "Brave Browser sync/logins",
        "ChatGPT Desktop",
        "Antigravity App & Standalone IDE",
        "Obsidian",
        "Telegram Desktop",
        "GitHub CLI (gh auth login)",
        "WhatsApp & Gemini native Brave PWAs"
    ],
    "files": sorted(
        os.path.relpath(os.path.join(r, f), stage)
        for r, _, fs in os.walk(stage) for f in fs
    ),
}
json.dump(manifest, open(os.path.join(stage, "manifest.json"), "w", encoding="utf-8"), indent=2)
PY

# 9. Inner per-file SHA256SUMS + archive creation with 0700 / 0600 permissions
(cd "${STAGE_DIR}" && find . -type f ! -name SHA256SUMS | sort | xargs sha256sum > SHA256SUMS)
chmod 600 "${STAGE_DIR}/SHA256SUMS"
tar -czf "${ARCHIVE}" -C "${BACKUP_ROOT}" "${STAGE_NAME}"
chmod 600 "${ARCHIVE}"
(cd "${BACKUP_ROOT}" && sha256sum "$(basename "${ARCHIVE}")" > "$(basename "${ARCHIVE}").sha256")
chmod 600 "${ARCHIVE}.sha256"

# 10. Extraction self-test in isolated /tmp
TMP_CHECK="$(mktemp -d)"
trap 'rm -rf "${TMP_CHECK}"' EXIT
tar -xzf "${ARCHIVE}" -C "${TMP_CHECK}"
(cd "${TMP_CHECK}/${STAGE_NAME}" && sha256sum -c SHA256SUMS >/dev/null)

echo "[PASS] Self-contained portable backup created & extraction-verified:"
echo "  Directory (0700) : ${STAGE_DIR}"
echo "  Archive   (0600) : ${ARCHIVE} ($(du -h "${ARCHIVE}" | awk '{print $1}'))"
echo "  Checksum  (0600) : ${ARCHIVE}.sha256"
echo "Next: ${REPO_ROOT}/scripts/20-backup-verify.sh '${ARCHIVE}'"
