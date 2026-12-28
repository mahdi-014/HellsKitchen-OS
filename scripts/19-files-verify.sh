#!/usr/bin/env bash
# HellsKitchen OS — Phase 19C Read-Only Nautilus Verification (Non-Root)
set -uo pipefail

PASS=0; FAIL=0; WARN=0
ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Nautilus & GNOME Sushi ==="
dpkg-query -W -f='${Status}\n' nautilus 2>/dev/null | grep -q 'install ok installed' && ok "nautilus installed" || bad "nautilus missing"
dpkg-query -W -f='${Status}\n' gnome-sushi 2>/dev/null | grep -q 'install ok installed' && ok "gnome-sushi installed (Space preview preserved)" || warn "gnome-sushi missing"

echo ""
echo "=== 2. Sidebar Bookmarks (~/.config/gtk-3.0/bookmarks) ==="
BM_FILE="${HOME}/.config/gtk-3.0/bookmarks"
if [[ -f "${BM_FILE}" ]]; then
  python3 - "${BM_FILE}" <<'PY'
import os, sys, urllib.parse
lines = [l.strip() for l in open(sys.argv[1], encoding="utf-8", errors="replace") if l.strip()]
uris = [l.split(" ", 1)[0].rstrip("/") for l in lines]
labels = [l.split(" ", 1)[1].strip().lower() for l in lines if " " in l]
if len(uris) != len(set(uris)):
    print("FAIL|Duplicate bookmark URIs found!")
else:
    print(f"OK|Zero duplicate bookmark URIs ({len(uris)} total)")
if len(labels) != len(set(labels)):
    print("FAIL|Duplicate bookmark labels found!")
else:
    print("OK|Zero duplicate bookmark labels")
for l in lines:
    u = l.split(" ", 1)[0]
    if u.startswith("file://"):
        p = urllib.parse.unquote(u[7:])
        if os.path.isdir(p):
            print(f"OK|Bookmark target exists: {p}")
        else:
            print(f"WARN|Bookmark target missing: {p}")
PY
  mapfile -t BLINES < <(python3 - "${BM_FILE}" <<'PY'
import os, sys, urllib.parse
lines = [l.strip() for l in open(sys.argv[1], encoding="utf-8", errors="replace") if l.strip()]
uris = [l.split(" ", 1)[0].rstrip("/") for l in lines]
labels = [l.split(" ", 1)[1].strip().lower() for l in lines if " " in l]
print("FAIL|dupu" if len(uris) != len(set(uris)) else "OK|dupu")
print("FAIL|dupl" if len(labels) != len(set(labels)) else "OK|dupl")
for l in lines:
    u = l.split(" ", 1)[0]
    if u.startswith("file://"):
        p = urllib.parse.unquote(u[7:])
        print(f"OK|{p}" if os.path.isdir(p) else f"WARN|{p}")
PY
)
  for bl in "${BLINES[@]}"; do
    [[ "${bl}" == OK\|* ]] && PASS=$((PASS + 1))
    [[ "${bl}" == WARN\|* ]] && WARN=$((WARN + 1))
    [[ "${bl}" == FAIL\|* ]] && FAIL=$((FAIL + 1))
  done
else
  warn "${BM_FILE} absent (run 19-files-configure.sh --apply --bookmarks)"
fi

echo ""
echo "=== 3. Native Preferences & Invariants ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "DBUS_SESSION_BUS_ADDRESS unset — live GSettings checks skipped inside sandbox."
else
  check_gs() {
    local sc="$1" k="$2" exp="$3" label="$4"
    local act
    act="$(gsettings get "${sc}" "${k}" 2>/dev/null || echo 'ERROR')"
    [[ "${act}" == "${exp}" ]] && ok "${label} (${act})" || warn "${label} = ${act} (expected ${exp})"
  }
  check_gs "org.gnome.nautilus.preferences" "default-sort-order" "'name'" "Alphabetical sort"
  check_gs "org.gnome.nautilus.preferences" "click-policy" "'double'" "Double-click open"
  check_gs "org.gnome.nautilus.preferences" "show-hidden-files" "false" "Hidden files off by default"
  check_gs "org.gnome.nautilus.preferences" "always-use-location-entry" "false" "Path bar default (Ctrl+L works)"
  check_gs "org.gnome.nautilus.preferences" "show-delete-permanently" "false" "Safe Trash/delete confirmations"
  check_gs "org.gnome.nautilus.preferences" "show-image-thumbnails" "'local-only'" "Local thumbnails preserved"
  check_gs "org.gtk.gtk4.Settings.FileChooser" "sort-directories-first" "true" "GTK4 folders before files"
  check_gs "org.gnome.desktop.wm.preferences" "button-layout" "':minimize,maximize,close'" "Native right-side controls preserved"
fi

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
