#!/usr/bin/env bash
# HellsKitchen OS — Phase 19B Read-Only Verification (Non-Root)
set -uo pipefail

PASS=0
FAIL=0
WARN=0
ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Native GNOME App Folders ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "DBUS_SESSION_BUS_ADDRESS unset — live folder & Dock checks skipped inside sandbox."
else
  python3 - <<'PY'
import ast, subprocess
def gg(s, k):
    return subprocess.check_output(["gsettings", "get", s, k], text=True, stderr=subprocess.DEVNULL).strip()
def pl(v):
    return [] if not v or v.startswith("@as") else list(ast.literal_eval(v))

favs = set(pl(gg("org.gnome.shell", "favorite-apps")))
children = pl(gg("org.gnome.desktop.app-folders", "folder-children"))
if not children:
    print("WARN|No app folders configured yet (run 19-app-grid.sh --apply).")
else:
    print(f"OK|{len(children)} app folders active: {children}")
seen = {}
dups = []
for fid in children:
    sc = f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{fid}/"
    apps = pl(gg(sc, "apps"))
    name = gg(sc, "name")
    vis = [a for a in apps if a not in favs]
    if len(vis) < 2 and len(apps) < 2:
        print(f"WARN|Folder {fid} ({name}) has <2 apps: {apps}")
    else:
        print(f"OK|Folder {fid} ({name}): {len(apps)} assigned / {len(vis)} non-Dock visible")
    for a in apps:
        if a in seen:
            dups.append((a, seen[a], fid))
        seen[a] = fid
if dups:
    print(f"FAIL|Duplicate folder memberships: {dups}")
else:
    print("OK|Zero duplicate folder memberships")
PY
  mapfile -t FLINES < <(python3 - <<'PY'
import ast, subprocess
def gg(s, k):
    return subprocess.check_output(["gsettings", "get", s, k], text=True, stderr=subprocess.DEVNULL).strip()
def pl(v):
    return [] if not v or v.startswith("@as") else list(ast.literal_eval(v))
favs = set(pl(gg("org.gnome.shell", "favorite-apps")))
children = pl(gg("org.gnome.desktop.app-folders", "folder-children"))
if not children:
    print("WARN|none")
else:
    print(f"OK|{len(children)}")
seen = {}; dups = []
for fid in children:
    sc = f"org.gnome.desktop.app-folders.folder:/org/gnome/desktop/app-folders/folders/{fid}/"
    apps = pl(gg(sc, "apps"))
    for a in apps:
        if a in seen: dups.append(a)
        seen[a] = fid
print("FAIL|dups" if dups else "OK|nodups")
PY
)
  for l in "${FLINES[@]}"; do
    [[ "$l" == OK\|* ]] && PASS=$((PASS + 1))
    [[ "$l" == WARN\|* ]] && WARN=$((WARN + 1))
    [[ "$l" == FAIL\|* ]] && FAIL=$((FAIL + 1))
  done

  echo ""
  echo "=== 2. Preserved Phase 19A.4 & Desktop Invariants ==="
  BL="$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null || echo '')"
  [[ "${BL}" == "':minimize,maximize,close'" ]] && ok "Native right-side button-layout = ${BL}" || warn "button-layout = ${BL}"
fi

echo ""
echo "=== 3. WhatsApp & Gemini Unique Icons ==="
for pair in \
  "hellskitchen-whatsapp|${HOME}/.local/share/applications/hellskitchen-whatsapp.desktop" \
  "hellskitchen-gemini|${HOME}/.local/share/applications/hellskitchen-gemini.desktop"; do
  id="${pair%%|*}"; df="${pair#*|}"
  FOUND=""
  for ext in svg png; do
    for sub in scalable 256x256; do
      cand="${HOME}/.local/share/icons/hicolor/${sub}/apps/${id}.${ext}"
      [[ -f "${cand}" ]] && FOUND="${cand}" && break 2
    done
  done
  if [[ -n "${FOUND}" ]]; then
    ok "Icon file present: ${FOUND}"
    python3 - "${FOUND}" <<'PY' >/dev/null 2>&1 && ok "Icon valid non-HTML image: ${id}" || bad "Icon invalid/HTML: ${FOUND}"
import sys
d = open(sys.argv[1], "rb").read()
assert len(d) >= 64 and not d[:512].lstrip().lower().startswith((b"<!doctype html", b"<html", b"\x7fELF", b"#!"))
assert d.startswith(b"\x89PNG\r\n\x1a\n") or b"<svg" in d[:1024].lower()
PY
  else
    warn "Icon not yet installed for ${id} (run 19-app-icons.sh --apply)"
  fi
  if [[ -f "${df}" ]]; then
    grep -q "^Icon=${id}$" "${df}" && ok "${df} uses Icon=${id}" || warn "${df} does not yet use Icon=${id}"
    command -v desktop-file-validate >/dev/null 2>&1 && (desktop-file-validate "${df}" >/dev/null 2>&1 && ok "desktop-file-validate passed: ${id}" || bad "desktop-file-validate failed: ${df}")
  fi
done

echo ""
echo "=== 4. Traffic-Light CSS Removed (Native Buttons Finalized) ==="
for ver in 3 4; do
  f="${HOME}/.config/gtk-${ver}.0/hellskitchen-window-controls.css"
  [[ ! -f "${f}" ]] && ok "GTK${ver} custom traffic-light CSS absent (native buttons)" || warn "GTK${ver} traffic-light CSS still present: ${f}"
done

echo ""
echo "=== 5. Visual Confirmation Reminder ==="
echo "Automated checks verify config & icon validity ONLY — inspect Super+A app grid visually."
echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
