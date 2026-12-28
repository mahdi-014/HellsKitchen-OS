#!/usr/bin/env bash
# HellsKitchen OS — Phase 20B Integrity, Safety, Privacy & Completeness Verifier
# Distinctly verifies:
#   A. Integrity (outer & inner SHA-256)
#   B. Archive safety (no traversal, absolute paths, or escaping symlinks)
#   C. Privacy exclusions (zero forbidden credentials/history/browser DBs)
#   D. Required component completeness (non-empty individual assets — NO empty dir pass!)
#   E. Recovery dependency completeness (entry point + modules + manifests + docs + standalone refs)
#   F. Restore simulation note (requires isolated --sim flag or test-recovery.sh)
# Missing required components ALWAYS produce [FAIL] and non-zero exit status!
# Usage: ./scripts/20-backup-verify.sh <path-to-portable-*.tar.gz> [--allow-offline-dconf]
set -euo pipefail

ARCHIVE="${1:-}"
ALLOW_OFFLINE_DCONF=0
[[ "${2:-}" == "--allow-offline-dconf" ]] && ALLOW_OFFLINE_DCONF=1

if [[ -z "${ARCHIVE}" || ! -f "${ARCHIVE}" ]]; then
  echo "Usage: $0 <path-to-portable-*.tar.gz> [--allow-offline-dconf]" >&2
  exit 1
fi

PASS=0; FAIL=0; WARN=0
ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== Phase 20B Backup Verification: ${ARCHIVE} ==="

# --- A. Integrity ---
echo ""
echo "--- A. Integrity ---"
SHA_FILE="${ARCHIVE}.sha256"
if [[ -f "${SHA_FILE}" ]]; then
  if (cd "$(dirname "${ARCHIVE}")" && sha256sum -c "$(basename "${SHA_FILE}")" >/dev/null 2>&1); then
    ok "Outer archive SHA-256 checksum verified"
  else
    bad "Outer archive SHA-256 checksum MISMATCH"
  fi
else
  bad "Missing outer checksum file: ${SHA_FILE}"
fi

# --- B. Archive Safety & C. Privacy Exclusions ---
echo ""
echo "--- B. Archive Safety & C. Privacy Exclusions ---"
if python3 - "${ARCHIVE}" <<'PY'
import fnmatch, sys, tarfile

FORBIDDEN_EXACT = {
    ".ssh", "id_rsa", "id_ed25519", "id_ecdsa", "id_dsa",
    ".gnupg", "secring.gpg", "keyrings", "BraveSoftware",
    ".zsh_history", ".bash_history", ".git-credentials", ".netrc",
    "Cookies", "Login Data", "Local State", "Session Storage",
}
FORBIDDEN_GLOBS = ["*.pem", "*.key", "*.kdbx", "*.sqlite", ".env", ".env.*"]

with tarfile.open(sys.argv[1], "r:*") as tf:
    for m in tf.getmembers():
        n = m.name
        parts = n.split("/")
        base = parts[-1]
        if n.startswith("/") or ".." in parts:
            raise SystemExit(f"UNSAFE archive path: {n}")
        if (m.issym() or m.islnk()) and (m.linkname.startswith("/") or m.linkname.startswith("..")):
            raise SystemExit(f"UNSAFE symlink: {n} -> {m.linkname}")
        if any(p in FORBIDDEN_EXACT for p in parts):
            raise SystemExit(f"FORBIDDEN credential/private path found: {n}")
        if base != ".env.example" and any(fnmatch.fnmatch(base, g) for g in FORBIDDEN_GLOBS):
            raise SystemExit(f"FORBIDDEN credential/db file found: {n}")
PY
then
  ok "Paths safe & zero forbidden credential/browser/history files found"
else
  bad "Archive safety or privacy exclusion FAILED"
fi

# Extract into isolated temp dir for D & E
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT
if ! tar -xzf "${ARCHIVE}" -C "${TMP_DIR}" 2>/dev/null; then
  bad "Extraction into isolated temp dir failed"
  echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
  exit 1
fi
SUB="$(find "${TMP_DIR}" -mindepth 1 -maxdepth 1 -type d | head -n1)"
if [[ -z "${SUB}" ]]; then
  bad "No root directory found inside archive"
  exit 1
fi

if [[ -f "${SUB}/SHA256SUMS" ]] && (cd "${SUB}" && sha256sum -c SHA256SUMS >/dev/null 2>&1); then
  ok "All inner per-file SHA256SUMS verified"
else
  bad "Inner SHA256SUMS missing or mismatch"
fi

# --- D. Required Component Completeness (NO empty dirs accepted!) ---
echo ""
echo "--- D. Required Component Completeness ---"
req_nonempty() {
  local rel="$1" label="$2"
  if [[ -s "${SUB}/${rel}" ]]; then
    ok "${label} (${rel})"
  else
    bad "MISSING/EMPTY: ${label} (${rel})"
  fi
}

req_nonempty "manifest.json"                            "Manifest"
req_nonempty "START-HERE.md"                            "Archive START-HERE.md"
req_nonempty "configs/hellskitchen.zsh"                 "Managed Zsh config"
req_nonempty "configs/zshrc-managed-block.zsh"          "Portable .zshrc managed block"
req_nonempty "configs/starship.toml"                    "Starship prompt config"
req_nonempty "configs/ptyxis-palettes/hellskitchen-graphite.palette" "Ptyxis palette"
req_nonempty "configs/git/gitignore_global"             "Global gitignore"
req_nonempty "inventories/brave-pwas.json"              "Brave PWA recovery metadata"
req_nonempty "inventories/apt-manual.txt"               "Manual APT inventory"

# Wallpaper image check (must exist, non-empty, valid image magic!)
WP_FILE="$(find "${SUB}/assets/wallpapers" -maxdepth 1 -type f 2>/dev/null | head -n1 || true)"
if [[ -n "${WP_FILE}" && -s "${WP_FILE}" ]] && python3 - "${WP_FILE}" <<'PY' >/dev/null 2>&1
import sys
h = open(sys.argv[1], "rb").read(32)
assert h.startswith(b"\x89PNG\r\n\x1a\n") or h.startswith(b"\xff\xd8\xff") or (h[:4]==b"RIFF" and h[8:12]==b"WEBP") or b"<svg" in h.lower()
PY
then
  ok "Wallpaper image present & valid (${WP_FILE#${SUB}/})"
else
  bad "MISSING/INVALID wallpaper image in assets/wallpapers/"
fi

# Targeted dconf exports — schema-aware & defaults-only aware (NEVER blindly accept empty files!)
# Counts every [PASS], [FAIL], and [WARN] accurately into Bash summary totals!
mapfile -t DCONF_OUT < <(python3 - "${SUB}" "${ALLOW_OFFLINE_DCONF}" <<'PY'
import json, os, sys

sub = sys.argv[1]
allow_offline = sys.argv[2] == "1"
mp = os.path.join(sub, "manifest.json")
try:
    manifest = json.load(open(mp, encoding="utf-8"))
except Exception as e:
    print(f"FAIL|Corrupted or unreadable manifest.json: {e}")
    raise SystemExit(0)

dconf_meta = manifest.get("dconf_exports", {})
if not isinstance(dconf_meta, dict):
    print("FAIL|manifest.json dconf_exports is not a valid object")
    raise SystemExit(0)

REQUIRED = ["background", "shell-favorites", "shell-keybindings", "wm-keybindings", "dash-to-dock"]
OPTIONAL_CHECK = [k for k in sorted(dconf_meta.keys()) if k not in REQUIRED]

def check_one(name):
    ini_rel = f"dconf/{name}.ini"
    ini_abs = os.path.join(sub, ini_rel)
    rec = dconf_meta.get(name)

    if allow_offline and rec is None and not os.path.exists(ini_abs):
        print(f"WARN|dconf export absent (allowed offline test mode): {ini_rel}")
        return

    if not os.path.isfile(ini_abs):
        print(f"FAIL|MISSING export file: {ini_rel}")
        return

    size = os.path.getsize(ini_abs)

    # Legacy manifest (no dconf_exports metadata) — cannot prove empty file is valid!
    if rec is None:
        if size > 0:
            print(f"PASS|Targeted dconf export (non-empty, legacy manifest): {ini_rel}")
        else:
            print(f"FAIL|EMPTY export without manifest export status (cannot verify defaults-only): {ini_rel}")
        return

    schema_ok = rec.get("schema_exists")
    export_ok = rec.get("dconf_export_ok") is True
    overrides = rec.get("explicit_override_count", -1)
    defaults_only = rec.get("defaults_only") is True
    eff_ref = rec.get("effective_ref_file")

    if schema_ok is False:
        print(f"FAIL|Schema missing/invalid for {ini_rel} ({rec.get('schema_id')})")
        return
    if not export_ok:
        print(f"FAIL|dconf dump FAILED for {ini_rel} (exit={rec.get('dconf_exit_code')})")
        return
    if overrides > 0 and size == 0:
        print(f"FAIL|LOST USER OVERRIDES: {ini_rel} is EMPTY but explicit_override_count={overrides}")
        return
    if size > 0:
        print(f"PASS|Targeted dconf export: {ini_rel} ({size}B, overrides={overrides})")
        return
    # size == 0: valid ONLY when manifest proves schema exists + export ok + 0 overrides + defaults_only
    if schema_ok is True and export_ok and overrides == 0 and defaults_only:
        if eff_ref:
            eff_abs = os.path.join(sub, eff_ref)
            if not os.path.isfile(eff_abs) or os.path.getsize(eff_abs) == 0:
                print(f"FAIL|Defaults-only export {ini_rel} missing effective reference file: {eff_ref}")
                return
        print(f"PASS|Valid default-only dconf export: {ini_rel} (schema OK, export OK, 0 explicit overrides, effective ref saved)")
    else:
        print(f"FAIL|Unexplained EMPTY export: {ini_rel} (schema={schema_ok}, ok={export_ok}, overrides={overrides}, defaults_only={defaults_only})")

for n in REQUIRED:
    check_one(n)
for n in OPTIONAL_CHECK:
    check_one(n)
PY
)
for dl in "${DCONF_OUT[@]}"; do
  dtag="${dl%%|*}"
  dmsg="${dl#*|}"
  case "${dtag}" in
    PASS) ok "${dmsg}" ;;
    WARN) warn "${dmsg}" ;;
    FAIL) bad "${dmsg}" ;;
  esac
done

# Ensure NO superseded CSS leaked into backup
if find "${SUB}" -name "hellskitchen-window-controls.css" 2>/dev/null | grep -q .; then
  bad "SUPERSEDED traffic-light CSS found inside portable archive!"
else
  ok "Zero superseded traffic-light CSS in archive"
fi

# --- E. Recovery Dependency Completeness ---
echo ""
echo "--- E. Recovery Dependency Completeness ---"
if [[ -x "${SUB}/recovery/setup.sh" ]]; then
  ok "recovery/setup.sh present & executable"
else
  bad "MISSING or non-executable: recovery/setup.sh"
fi

for req_m in recovery/manifests/applications.json recovery/manifests/modules.json recovery/manifests/exclusions.txt; do
  req_nonempty "${req_m}" "Manifest ${req_m}"
done

if [[ -f "${SUB}/recovery/manifests/modules.json" ]]; then
  python3 - "${SUB}" <<'PY' && ok "Every declared module in modules.json exists & is executable" || bad "Declared recovery module missing/non-executable!"
import json, os, sys
sub = sys.argv[1]
mods = json.load(open(os.path.join(sub, "recovery/manifests/modules.json")))
for m in mods["approved_modules"]:
    p = os.path.join(sub, "recovery", m["script"])
    assert os.path.isfile(p) and os.access(p, os.X_OK), p
PY
fi

for sc in scripts/20-recovery-audit.sh scripts/20-backup-verify.sh scripts/20-backup.sh; do
  if [[ -x "${SUB}/${sc}" ]]; then
    ok "Bundled helper script executable: ${sc}"
  else
    bad "MISSING or non-executable helper script: ${sc}"
  fi
done

for doc in README.md docs/BACKUP_GUIDE.md docs/FRESH_INSTALL_GUIDE.md docs/DISASTER_RECOVERY.md \
           docs/PRIVATE_DATA_BACKUP.md docs/EXTERNAL_BACKUP_GUIDE.md docs/MAINTENANCE_GUIDE.md \
           docs/FINAL_CONFIGURATION.md; do
  req_nonempty "${doc}" "Doc ${doc}"
done

echo ""
echo "--- F. Standalone Audit & Dry-Run Note ---"
echo "Run standalone test on extracted archive with: ./recovery/tests/test-recovery.sh"
echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
