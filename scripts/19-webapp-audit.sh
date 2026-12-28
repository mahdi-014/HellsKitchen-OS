#!/usr/bin/env bash
# HellsKitchen OS — Phase 19B.2 Read-Only Web Application & Dock Identity Audit
# Zero sudo. Zero modifications. Zero access to browsing history, cookies, messages, or passwords.
# Saves report under /home/mahdi/Ubuntu-Setup/logs/.
set -uo pipefail

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
LOG_DIR="${REPO_ROOT}/logs"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase19b2-webapp-audit-${STAMP}.txt"
mkdir -p "${LOG_DIR}"

python3 - <<'PY' | tee "${OUT}"
import ast, glob, os, re, subprocess

app_dir = os.path.expanduser("~/.local/share/applications")

def parse_desktop(path):
    kv = {}
    in_main = False
    try:
        with open(path, encoding="utf-8", errors="replace") as fh:
            for line in fh:
                s = line.strip()
                if s == "[Desktop Entry]":
                    in_main = True; continue
                if s.startswith("[") and s != "[Desktop Entry]":
                    in_main = False; continue
                if in_main and "=" in s and not s.startswith("#"):
                    k, v = s.split("=", 1)
                    kv.setdefault(k, v)
    except OSError:
        return None
    return kv

def gget(sc, k):
    if not os.environ.get("DBUS_SESSION_BUS_ADDRESS"):
        return None
    try:
        return subprocess.check_output(["gsettings", "get", sc, k], text=True, stderr=subprocess.DEVNULL).strip()
    except Exception:
        return None

def parse_list(val):
    if not val or val.startswith("@as"):
        return []
    try:
        v = ast.literal_eval(val)
        return [str(x) for x in v] if isinstance(v, list) else []
    except Exception:
        return []

print("============================================================")
print("HellsKitchen OS — Phase 19B.2 Web App Identity Audit")
print("============================================================")
has_dbus = bool(os.environ.get("DBUS_SESSION_BUS_ADDRESS"))
print(f"SESSION_TYPE : {os.environ.get('XDG_SESSION_TYPE', 'unset')}")
print(f"DBUS_SESSION : {'present' if has_dbus else 'UNSET (live shortcuts/dock skipped)'}")

print("\n=== 1. Custom URL-Mode Launchers (--app=https://) ===")
for name in ("hellskitchen-whatsapp.desktop", "hellskitchen-gemini.desktop"):
    p = os.path.join(app_dir, name)
    if os.path.isfile(p):
        kv = parse_desktop(p) or {}
        print(f"  FOUND: {name}")
        for k in ("Name", "Exec", "Icon", "StartupWMClass", "NoDisplay"):
            if k in kv:
                print(f"    {k} = {kv[k]}")
    else:
        print(f"  ABSENT: {name}")

print("\n=== 2. Brave-Generated Native PWA Launchers (--app-id=) ===")
pwas = []
if os.path.isdir(app_dir):
    for p in sorted(glob.glob(f"{app_dir}/*.desktop")):
        bid = os.path.basename(p)
        kv = parse_desktop(p) or {}
        ex = kv.get("Exec", "")
        if "--app-id=" in ex:
            m_id = re.search(r"--app-id=([a-z0-9]+)", ex, re.I)
            m_prof = re.search(r"--profile-directory=([^\s]+)", ex)
            pwas.append((bid, kv, m_id.group(1) if m_id else "?", m_prof.group(1) if m_prof else "<default>"))

if not pwas:
    print("  [NONE FOUND] Neither WhatsApp nor Gemini is installed as a native Brave PWA yet.")
    print("  To install via Brave:")
    print("    1. Open https://web.whatsapp.com/ (or https://gemini.google.com/) in Brave.")
    print("    2. Brave Menu (≡) -> Cast, save, and share -> Install page as app...")
    print("    3. Confirm 'Install' -> Brave generates ~/.local/share/applications/brave-<app-id>-Default.desktop")
else:
    for bid, kv, app_id, prof in pwas:
        print(f"  FOUND: {bid}")
        print(f"    Name           = {kv.get('Name', '?')}")
        print(f"    App ID         = {app_id}")
        print(f"    Profile        = {prof}")
        print(f"    Exec           = {kv.get('Exec', '?')}")
        print(f"    Icon           = {kv.get('Icon', '?')}")
        print(f"    StartupWMClass = {kv.get('StartupWMClass', '<unset>')}")
        print(f"    NoDisplay      = {kv.get('NoDisplay', 'false')}")

print("\n=== 3. GNOME Dock Favorites & Communication Folder ===")
if has_dbus:
    favs = parse_list(gget("org.gnome.shell", "favorite-apps"))
    print(f"  favorite-apps ({len(favs)}): {favs}")
    comm_apps = parse_list(gget("org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/Communication/", "apps"))
    print(f"  Communication folder: {comm_apps}")
else:
    print("  [SKIP] DBUS_SESSION_BUS_ADDRESS unset.")

print("\n=== 4. Existing Web-App Keyboard Shortcuts ===")
if has_dbus:
    for slug in ("hellskitchen-whatsapp", "hellskitchen-gemini"):
        sc = f"org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/{slug}/"
        print(f"  {slug}: bind={gget(sc, 'binding')} cmd={gget(sc, 'command')}")
else:
    print("  [SKIP] DBUS_SESSION_BUS_ADDRESS unset.")

print("\n=== 5. Inspect Live Wayland Runtime Window Identity ===")
print("  Under GNOME Wayland, run Brave PWA first, then press Alt+F2 -> type 'lg' -> Enter -> Windows tab.")
print("  Look for the window's exact wm_class / app_id (typically 'crx_<app-id>' or 'brave-<app-id>-Default').")
print("  If it reports 'brave-browser', the window was launched via URL '--app=' or lacks a matching PWA ID.")
print("\nZero settings or files were modified.")
PY
