#!/usr/bin/env bash
# HellsKitchen OS — Phase 19H Windows-Style Clipboard History Configurator
# Target: clipboard-history@manouchehr (https://extensions.gnome.org/extension/10613/clipboard-history/)
#
# Strict Safety:
#   - Default: read-only preview. Explicit --apply required. NEVER runs as root/sudo.
#   - Discovers actual installed schema & keys dynamically via --schemadir (ZERO guessed keys!).
#   - Checks GNOME 50 compatibility & duplicate clipboard extensions before changing anything.
#   - Frees <Super>v from toggle-message-tray ONLY while preserving <Super>m for notifications!
#   - NEVER backs up or logs clipboard contents (~/.cache/clipboard-history@manouchehr/).
#   - Preserves Print & Super+Shift+S screenshot shortcuts untouched.
#
# Usage:
#   ./scripts/19h-clipboard-apply.sh [--dry-run | --apply]
set -euo pipefail

DO_APPLY=0
for arg in "$@"; do
  case "${arg}" in
    --apply)   DO_APPLY=1 ;;
    --dry-run) DO_APPLY=0 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

EXT_UUID="clipboard-history@manouchehr"
EXT_DIR=""
for c in "${HOME}/.local/share/gnome-shell/extensions/${EXT_UUID}" "/usr/share/gnome-shell/extensions/${EXT_UUID}"; do
  [[ -d "${c}" ]] && EXT_DIR="${c}" && break
done

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "[PREVIEW/DRY-RUN] Zero changes will be made. Pass --apply to configure."
fi

if [[ -z "${EXT_DIR}" ]]; then
  echo "INFO: '${EXT_UUID}' is NOT installed yet."
  echo "Install from Extension Manager or https://extensions.gnome.org/extension/10613/clipboard-history/"
  echo "Then re-run: $0 --dry-run"
  [[ "${DO_APPLY}" -eq 1 ]] && exit 1 || exit 0
fi

# Verify GNOME 50 compatibility
META="${EXT_DIR}/metadata.json"
if [[ -f "${META}" ]]; then
  python3 - "${META}" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
vers = [str(v) for v in m.get("shell-version", [])]
print(f"Extension: {m.get('name')} v{m.get('version')} | Declared shell-version: {', '.join(vers)}")
if not any(v == "50" or v.startswith("50.") for v in vers):
    raise SystemExit("ERROR: Extension does NOT declare GNOME Shell 50 compatibility. Aborting safely.")
PY
fi

SCHEMA_DIR="${EXT_DIR}/schemas"
if [[ ! -f "${SCHEMA_DIR}/gschemas.compiled" ]]; then
  echo "ERROR: Missing ${SCHEMA_DIR}/gschemas.compiled — cannot verify schema safely." >&2
  exit 1
fi

SCHEMA_ID="$(grep -hoE 'schema id="[^"]+"' "${SCHEMA_DIR}"/*.xml 2>/dev/null | head -n1 | cut -d'"' -f2 || true)"
if [[ -z "${SCHEMA_ID}" ]]; then
  echo "ERROR: Could not detect schema ID in ${SCHEMA_DIR}." >&2
  exit 1
fi
echo "Detected schema: ${SCHEMA_ID}"

if [[ "${DO_APPLY}" -eq 1 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside active GNOME Wayland session." >&2
  exit 1
fi

# Refuse if a competing clipboard extension is enabled
if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && command -v gnome-extensions >/dev/null 2>&1; then
  DUP="$(gnome-extensions list --enabled 2>/dev/null | grep -iE "clip|gpaste|pano" | grep -vx "${EXT_UUID}" || true)"
  if [[ -n "${DUP}" ]]; then
    echo "ERROR: Competing clipboard extension already enabled (${DUP}). Resolve duplicate first!" >&2
    exit 1
  fi
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="${BACKUP_ROOT}/phase19h-clipboard-${STAMP}.tsv"
PTR="${BACKUP_ROOT}/phase19h-clipboard-latest.path"

DO_APPLY="${DO_APPLY}" SCHEMA_DIR="${SCHEMA_DIR}" SCHEMA_ID="${SCHEMA_ID}" \
EXT_UUID="${EXT_UUID}" BACKUP_ROOT="${BACKUP_ROOT}" BACKUP_FILE="${BACKUP_FILE}" PTR="${PTR}" \
python3 - <<'PY'
import ast, os, subprocess, sys

do_apply = os.environ["DO_APPLY"] == "1"
sdir = os.environ["SCHEMA_DIR"]
sid = os.environ["SCHEMA_ID"]
ext_uuid = os.environ["EXT_UUID"]
broot = os.environ["BACKUP_ROOT"]
bfile = os.environ["BACKUP_FILE"]
ptr = os.environ["PTR"]

def gs_ext_get(k):
    return subprocess.check_output(["gsettings", "--schemadir", sdir, "get", sid, k], text=True).strip()

def gs_ext_range(k):
    return subprocess.check_output(["gsettings", "--schemadir", sdir, "range", sid, k], text=True).strip()

def gs_ext_set(k, v):
    subprocess.check_call(["gsettings", "--schemadir", sdir, "set", sid, k, v])

keys = set(subprocess.check_output(["gsettings", "--schemadir", sdir, "list-keys", sid], text=True).splitlines())
print(f"Installed schema keys ({len(keys)}): {sorted(keys)}")

# Backup helper (saves ONLY GSettings metadata — NEVER clipboard contents!)
saved_keys = set()
def record_orig(schema, key, val):
    if not do_apply:
        return
    if not os.path.isfile(ptr):
        os.makedirs(broot, exist_ok=True)
        with open(bfile, "w", encoding="utf-8") as fh:
            fh.write("# HellsKitchen Phase 19H Clipboard Settings Backup (NO clipboard data!)\n")
        with open(ptr, "w", encoding="utf-8") as fh:
            fh.write(bfile + "\n")
    sf = open(ptr).read().strip()
    if (schema, key) in saved_keys:
        return
    saved_keys.add((schema, key))
    if os.path.isfile(sf) and any(l.startswith(f"{schema}\t{key}\t") for l in open(sf)):
        return
    with open(sf, "a", encoding="utf-8") as fh:
        fh.write(f"{schema}\t{key}\t{sdir if schema == sid else '-'}\t{val}\n")

# 1. Free <Super>v from toggle-message-tray ONLY while preserving <Super>m!
mt_raw = subprocess.check_output(["gsettings", "get", "org.gnome.shell.keybindings", "toggle-message-tray"], text=True).strip()
mt_list = [] if mt_raw.startswith("@as") else list(ast.literal_eval(mt_raw))
has_super_v = any(x.lower() == "<super>v" for x in mt_list)
if has_super_v:
    new_mt = [x for x in mt_list if x.lower() != "<super>v"]
    if not any(x.lower() == "<super>m" for x in new_mt):
        new_mt.append("<Super>m")
    new_mt_s = "[" + ", ".join(repr(x) for x in new_mt) + "]"
    if do_apply:
        record_orig("org.gnome.shell.keybindings", "toggle-message-tray", mt_raw)
        subprocess.check_call(["gsettings", "set", "org.gnome.shell.keybindings", "toggle-message-tray", new_mt_s])
        print(f"  [APPLIED] Freed Super+V; notifications preserved on Super+M: {mt_raw} -> {new_mt_s}")
    else:
        print(f"  [DRY-RUN] Would update toggle-message-tray: {mt_raw} -> {new_mt_s} (preserves Super+M)")
else:
    print(f"  [OK] Super+V already free on toggle-message-tray ({mt_raw})")

# 2. Candidate mapping table — ONLY applies keys that genuinely exist AND match expected type!
DESIRED = [
    ("History limit = 25",          ["history-size", "max-history-size", "cache-size", "max-entries"], "25",        "type i"),
    ("Toggle shortcut = Super+V",   ["toggle-shortcut", "toggle-menu", "shortcut"],                    "['<Super>v']", "type as"),
    ("Image history = true",        ["enable-images", "save-images", "track-images", "history-images"], "true",     "type b"),
    ("Text history = true",         ["enable-text", "save-text", "track-text"],                        "true",      "type b"),
    ("Search enabled = true",       ["enable-search", "show-search"],                                  "true",      "type b"),
    ("Pinning enabled = true",      ["enable-pinning", "enable-favorites"],                            "true",      "type b"),
    ("Auto-paste enabled = true",   ["auto-paste", "paste-on-select", "enable-auto-paste"],            "true",      "type b"),
    ("Hide panel indicator = true", ["hide-indicator", "hide-panel-icon", "show-indicator"],           "auto_hide", "type b"),
    ("Sensitive filter = true",     ["ignore-sensitive", "filter-sensitive", "skip-passwords"],        "true",      "type b"),
]

print("\n=== Dynamic Schema Mapping ===")
for label, cands, target_val, expected_type in DESIRED:
    matched = next((k for k in cands if k in keys), None)
    if not matched:
        print(f"  [UNMAPPED] {label} (no matching key in installed schema — set manually in Extension prefs if supported)")
        continue
    rng = gs_ext_range(matched)
    if rng != expected_type:
        print(f"  [SKIP] {label}: key '{matched}' has type '{rng}' (expected '{expected_type}')")
        continue
    val = ("false" if matched == "show-indicator" else "true") if target_val == "auto_hide" else target_val
    cur = gs_ext_get(matched)
    if cur == val:
        print(f"  [OK] {label} ({matched} = {cur})")
    elif do_apply:
        record_orig(sid, matched, cur)
        gs_ext_set(matched, val)
        print(f"  [APPLIED] {label}: {matched}: {cur} -> {val}")
    else:
        print(f"  [DRY-RUN] {label}: {matched}: {cur} -> {val}")

if do_apply:
    subprocess.run(["gnome-extensions", "enable", ext_uuid], check=False)
    print(f"\n[ENABLED] {ext_uuid}")
    print("Note: Test Super+V (clipboard), Super+M (notifications), text/image copy & auto-paste physically!")
PY
