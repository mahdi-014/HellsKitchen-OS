#!/usr/bin/env bash
# HellsKitchen OS — Phase 19B.2 Web App Identity & Dock Integration Verification (Non-Root)
# Explicitly distinguishes:
#   1. Launcher icons       2. Runtime app identity (--app-id / StartupWMClass)
#   3. Independent Dock icon (MANUAL VISUAL CHECK!)   4. Preserved login profile
#   5. Keyboard shortcuts   6. No duplicate visible launchers
set -uo pipefail

PASS=0; FAIL=0; WARN=0
ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

python3 - <<'PY'
import ast, glob, os, re, subprocess

app_dir = os.path.expanduser("~/.local/share/applications")
has_dbus = bool(os.environ.get("DBUS_SESSION_BUS_ADDRESS"))
PASS = FAIL = WARN = 0

def ok(m):   global PASS; PASS += 1; print(f"[PASS] {m}")
def warn(m): global WARN; WARN += 1; print(f"[WARN] {m}")
def bad(m):  global FAIL; FAIL += 1; print(f"[FAIL] {m}")

def parse_desktop(p):
    kv = {}; in_main = False
    with open(p, encoding="utf-8", errors="replace") as fh:
        for line in fh:
            s = line.strip()
            if s == "[Desktop Entry]": in_main = True; continue
            if s.startswith("[") and s != "[Desktop Entry]": in_main = False; continue
            if in_main and "=" in s and not s.startswith("#"):
                k, v = s.split("=", 1); kv.setdefault(k, v)
    return kv

def gget(sc, k):
    try: return subprocess.check_output(["gsettings", "get", sc, k], text=True, stderr=subprocess.DEVNULL).strip()
    except Exception: return ""

for slug, label, icon_id, old_id in [
    ("whatsapp", "WhatsApp", "hellskitchen-whatsapp", "hellskitchen-whatsapp.desktop"),
    ("gemini", "Gemini", "hellskitchen-gemini", "hellskitchen-gemini.desktop"),
]:
    print(f"\n=== {label} ===")
    pwas = []
    vis_count = 0
    if os.path.isdir(app_dir):
        for p in sorted(glob.glob(f"{app_dir}/*.desktop")):
            bid = os.path.basename(p)
            kv = parse_desktop(p)
            if slug in kv.get("Name", "").lower():
                if kv.get("NoDisplay", "").lower() != "true" and kv.get("Hidden", "").lower() != "true":
                    vis_count += 1
                if not bid.startswith("hellskitchen-") and "--app-id=" in kv.get("Exec", ""):
                    pwas.append((bid, kv))
    if not pwas:
        warn(f"Native Brave PWA launcher for {label} not found yet (install via Brave menu first).")
        continue
    bid, kv = pwas[0]
    ex = kv.get("Exec", "")
    wm = kv.get("StartupWMClass", "")
    ic = kv.get("Icon", "")
    # 1. Launcher icon
    if ic:
        ok(f"1. Launcher icon configured: Icon={ic} ({bid})")
    else:
        bad(f"1. Launcher icon missing in {bid}")
    # 2. Runtime app identity metadata
    m_id = re.search(r"--app-id=([a-z0-9]+)", ex, re.I)
    if m_id and wm:
        ok(f"2. PWA identity present: --app-id={m_id.group(1)}, StartupWMClass={wm}")
    else:
        warn(f"2. Incomplete PWA identity metadata in {bid} (wm={wm!r})")
    # 3. Independent Dock icon (honestly manual!)
    warn("3. Running Dock grouping requires MANUAL visual check (launch app & verify separate Dock icon, or Alt+F2 -> 'lg' -> Windows).")
    # 4. Preserved profile / login session
    if "--profile-directory=" in ex:
        m_prof = re.search(r"--profile-directory=([^\s]+)", ex)
        ok(f"4. Profile preserved: --profile-directory={m_prof.group(1)}")
    else:
        ok("4. Uses default Brave profile (no separate profile created)")
    # 5. Shortcut check
    if has_dbus:
        sc = f"org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/{icon_id}/"
        cmd = gget(sc, "command")
        if m_id and f"--app-id={m_id.group(1)}" in cmd:
            ok(f"5. Shortcut points to native PWA: {cmd}")
        else:
            warn(f"5. Shortcut command = {cmd} (not yet migrated to --app-id={m_id.group(1) if m_id else '?'})")
    else:
        warn("5. DBUS_SESSION_BUS_ADDRESS unset — shortcut check skipped.")
    # 6. Duplicate visible launchers check
    if vis_count == 1:
        ok(f"6. Exactly 1 visible '{label}' launcher (zero duplicates)")
    else:
        warn(f"6. {vis_count} visible '{label}' launchers detected (pass --retire-old after confirming PWA works)")

print(f"\nSUMMARY: PASS={PASS} FAIL={FAIL} WARN={WARN}")
raise SystemExit(0 if FAIL == 0 else 1)
PY
