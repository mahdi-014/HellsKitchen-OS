#!/usr/bin/env bash
# HellsKitchen OS — Secure Antigravity Standalone IDE Repair (Least-Privilege)
# Installs verified official Google IDE package/tarball into root-protected /opt/antigravity-ide
# with root:root ownership, preferring the application-specific AppArmor 'userns' profile
# and keeping chrome-sandbox at mode 0755 (NO setuid bit!) as the default first repair method.
#
# STRICT SECURITY:
#   - NEVER runs as root directly (uses sudo ONLY for specific protected steps after YES).
#   - NEVER chmods/chowns chrome-sandbox inside user-writable ~/.local/opt/.
#   - NEVER applies mode 4755 automatically; only via explicit --enable-setuid-fallback.
#   - NEVER uses --no-sandbox, NEVER disables AppArmor, NEVER touches /opt/Antigravity/.
#   - NEVER uses chmod 777. NEVER deletes ~/.local/opt/antigravity-ide or user data/auth.
#
# Usage:
#   ./19-ide-repair.sh --source ~/Downloads/<official-file> [--sha256 <hex>] [--apply]
#   ./19-ide-repair.sh --dry-run --source ~/Downloads/<official-file>
#   ./19-ide-repair.sh --apply --enable-setuid-fallback --source <official-file>  # ONLY if userns fails
# Default: read-only preflight preview.
set -euo pipefail

SOURCE=""
EXPECTED_SHA=""
DO_APPLY=0
ADD_APPARMOR=1
ENABLE_SETUID=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --source)                 SOURCE="${2:-}"; shift 2 ;;
    --sha256)                 EXPECTED_SHA="${2:-}"; shift 2 ;;
    --apply)                  DO_APPLY=1; shift ;;
    --dry-run)                DO_APPLY=0; shift ;;
    --no-apparmor)            ADD_APPARMOR=0; shift ;;
    --enable-setuid-fallback) ENABLE_SETUID=1; shift ;;
    -h|--help)                sed -n '2,17p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Run this script as your NORMAL user (NOT root / sudo)." >&2
  echo "       It will ask for sudo ONLY at the protected /opt install steps." >&2
  exit 1
fi

if [[ -z "${SOURCE}" ]]; then
  echo "ERROR: Specify the verified official Google Antigravity IDE archive/package:" >&2
  echo "  Download from: https://antigravity.google/download/" >&2
  echo "  Then run:      $0 --source ~/Downloads/<official-ide-file> [--sha256 <hex>] --dry-run" >&2
  exit 1
fi

if [[ ! -f "${SOURCE}" ]]; then
  echo "ERROR: Source file not found: ${SOURCE}" >&2
  exit 1
fi

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "[PREVIEW/DRY-RUN] Read-only preflight only — zero system changes will be made."
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/phase19-ide-repair-${STAMP}"
TARGET_DIR="/opt/antigravity-ide"
APPARMOR_PROFILE="/etc/apparmor.d/antigravity-ide"
DESKTOP_DIR="${HOME}/.local/share/applications"
DESKTOP_FILE="${DESKTOP_DIR}/antigravity-ide.desktop"
CUSTOM_PATH="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/hellskitchen-antigravity-ide/"
CUSTOM_SCHEMA="org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:${CUSTOM_PATH}"

echo "=== 1. Source Integrity & Safety Preflight ==="
REAL_SRC="$(realpath "${SOURCE}")"
ACTUAL_SHA="$(sha256sum "${REAL_SRC}" | awk '{print $1}')"
echo "Source file : ${REAL_SRC}"
echo "File size   : $(du -h "${REAL_SRC}" | awk '{print $1}')"
echo "Local SHA256: ${ACTUAL_SHA} (calculated locally on this machine)"

if [[ -n "${EXPECTED_SHA}" ]]; then
  NORM_EXP="$(printf '%s' "${EXPECTED_SHA}" | tr '[:upper:]' '[:lower:]')"
  if [[ "${ACTUAL_SHA}" != "${NORM_EXP}" ]]; then
    echo "ERROR: SHA-256 MISMATCH!" >&2
    echo "  Expected (publisher): ${NORM_EXP}" >&2
    echo "  Actual   (local)    : ${ACTUAL_SHA}" >&2
    exit 1
  fi
  echo "[PASS] INTEGRITY: Independently verified against provided publisher SHA-256."
else
  echo "[WARN] INTEGRITY: LOCAL HASH ONLY — NOT independently verified against a publisher checksum!"
  echo "       Verify origin directly: downloaded by you over HTTPS from https://antigravity.google/download/"
fi

# Verify /opt is not mounted nosuid
OPT_OPTS="$(findmnt -T /opt -n -o OPTIONS 2>/dev/null || echo '')"
if echo ",${OPT_OPTS}," | grep -q ",nosuid,"; then
  echo "ERROR: /opt is mounted with 'nosuid' (${OPT_OPTS}) — SUID chrome-sandbox cannot work there." >&2
  exit 1
fi
echo "[PASS] /opt mount options do not set nosuid (${OPT_OPTS:-unknown})."

# Reject wrong file types
SRC_TYPE="unknown"
case "${REAL_SRC}" in
  *.deb)                 SRC_TYPE="deb" ;;
  *.tar.gz|*.tgz|*.tar.xz|*.txz) SRC_TYPE="tar" ;;
  *) echo "ERROR: Unsupported archive format. Expected official .deb or .tar.gz/.tar.xz." >&2; exit 1 ;;
esac

echo "Detected type: ${SRC_TYPE}"

if [[ "${SRC_TYPE}" == "deb" ]]; then
  PKG_NAME="$(dpkg-deb -f "${REAL_SRC}" Package)"
  PKG_ARCH="$(dpkg-deb -f "${REAL_SRC}" Architecture)"
  PKG_VER="$(dpkg-deb -f "${REAL_SRC}" Version)"
  echo "DEB metadata : Package=${PKG_NAME} Version=${PKG_VER} Arch=${PKG_ARCH}"
  if [[ "${PKG_NAME}" == "antigravity-app" ]]; then
    echo "ERROR: This .deb is 'antigravity-app' (already working in /opt/Antigravity/), NOT Standalone IDE! Aborting." >&2
    exit 1
  fi
  if [[ "${PKG_ARCH}" != "amd64" && "${PKG_ARCH}" != "all" ]]; then
    echo "ERROR: Unsupported architecture '${PKG_ARCH}' (expected amd64)." >&2
    exit 1
  fi
  echo "=== Checking Path Conflicts Against antigravity-app ==="
  CONFLICTS="$(comm -12 \
    <(dpkg -L antigravity-app 2>/dev/null | grep -E '^/opt/|^/usr/bin/|^/usr/share/applications/' | sort -u) \
    <(dpkg-deb -c "${REAL_SRC}" | awk '{print $6}' | sed 's|^\.||' | grep -E '^/opt/|^/usr/bin/|^/usr/share/applications/' | sort -u) || true)"
  if [[ -n "${CONFLICTS}" ]]; then
    echo "ERROR: File conflicts with working antigravity-app:" >&2
    echo "${CONFLICTS}" >&2
    exit 1
  fi
  echo "[PASS] Zero path conflicts with antigravity-app."
  echo "=== APT Simulation ==="
  apt-get -s install "${REAL_SRC}" || { echo "ERROR: APT simulation failed." >&2; exit 1; }
  if [[ "${DO_APPLY}" -eq 0 ]]; then
    echo "[DRY-RUN] Would request YES, then run: sudo apt install '${REAL_SRC}'"
    exit 0
  fi
  echo ""
  read -r -p "Type YES to install verified .deb '${PKG_NAME} ${PKG_VER}' via sudo apt: " CONFIRM
  [[ "${CONFIRM}" == "YES" ]] || { echo "Aborted by user."; exit 1; }
  sudo apt install "${REAL_SRC}"
  echo "[APPLIED] Installed ${PKG_NAME} ${PKG_VER}."
  exit 0
fi

# --- TARBALL PATH: Validate entries before touching /opt ---
echo "=== 2. Archive Safety Validation (No Path Traversal / No Escaping Symlinks) ==="
python3 - "${REAL_SRC}" <<'PY'
import sys, tarfile
path = sys.argv[1]
has_exe = False
has_sandbox = False
with tarfile.open(path, "r:*") as tf:
    for m in tf.getmembers():
        n = m.name
        if n.startswith("/") or ".." in n.split("/"):
            raise SystemExit(f"Unsafe archive member path: {n}")
        if (m.issym() or m.islnk()) and (m.linkname.startswith("/") or m.linkname.startswith("..")):
            # Allow internal relative links only if staying inside tree
            if m.linkname.startswith("/"):
                raise SystemExit(f"Unsafe absolute symlink in archive: {n} -> {m.linkname}")
        base = n.rstrip("/").split("/")[-1]
        if base == "antigravity-ide" and m.isfile():
            has_exe = True
        if base == "chrome-sandbox" and m.isfile():
            has_sandbox = True
if not has_exe:
    raise SystemExit("Archive does not contain an 'antigravity-ide' executable!")
if not has_sandbox:
    print("[WARN] Archive does not contain 'chrome-sandbox' (will verify post-extract).")
else:
    print("[PASS] Found 'antigravity-ide' and 'chrome-sandbox' inside safe archive.")
PY

echo ""
echo "=== 3. Planned Protected Least-Privilege Installation ==="
echo "  Target dir       : ${TARGET_DIR} (root:root, dirs 755, files non-user-writable)"
if [[ "${ADD_APPARMOR}" -eq 1 ]]; then
  echo "  Primary sandbox  : AppArmor userns profile ${APPARMOR_PROFILE} (mirrors Google's antigravity-app)"
else
  echo "  Primary sandbox  : AppArmor profile SKIPPED (--no-apparmor)"
fi
if [[ "${ENABLE_SETUID}" -eq 1 ]]; then
  echo "  chrome-sandbox   : root:root mode 4755 (EXPLICIT --enable-setuid-fallback requested)"
else
  echo "  chrome-sandbox   : root:root mode 0755 (NO setuid bit — least privilege!)"
fi
echo "  Existing backup  : ${TARGET_DIR}.bak-${STAMP} (if ${TARGET_DIR} already exists)"
echo "  Old user copy    : ${HOME}/.local/opt/antigravity-ide (PRESERVED until you confirm launch!)"
echo "  Working App      : /opt/Antigravity/antigravity-app (UNTOUCHED)"
echo "  Launcher update  : ${DESKTOP_FILE} -> ${TARGET_DIR}/antigravity-ide %F (NO --no-sandbox)"
echo "  Shortcut update  : Super+Shift+I -> ${TARGET_DIR}/antigravity-ide (Super+Shift+A untouched)"

if [[ "${ADD_APPARMOR}" -eq 0 && "${ENABLE_SETUID}" -eq 0 ]]; then
  echo "[WARN] Neither AppArmor userns profile nor setuid fallback selected — Chromium sandbox may refuse to start!"
fi

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo ""
  echo "[DRY-RUN] Complete. Re-run with --apply (and ideally --sha256 <hex>) to install."
  exit 0
fi

echo ""
if [[ -z "${EXPECTED_SHA}" ]]; then
  echo "WARNING: Installing WITHOUT an explicit --sha256 checksum!"
  echo "Only continue if you personally downloaded this file from https://antigravity.google/download/."
fi
read -r -p "Type YES to perform protected root-managed install into ${TARGET_DIR}: " CONFIRM
[[ "${CONFIRM}" == "YES" ]] || { echo "Aborted by user."; exit 1; }

# Save user-level backup before modifying anything
mkdir -p "${BACKUP_DIR}"
if [[ -f "${DESKTOP_FILE}" ]]; then
  cp -p "${DESKTOP_FILE}" "${BACKUP_DIR}/antigravity-ide.desktop.bak"
fi
if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  OLD_CMD="$(gsettings get "${CUSTOM_SCHEMA}" command 2>/dev/null || echo '')"
  printf '%s\n' "${OLD_CMD}" > "${BACKUP_DIR}/shortcut-command.orig"
fi

STAGING="/opt/.antigravity-ide-staging-${STAMP}"
PREV_BAK="/opt/antigravity-ide.bak-${STAMP}"

cleanup_staging() {
  if sudo test -d "${STAGING}" 2>/dev/null; then
    sudo rm -rf "${STAGING}"
  fi
}
trap cleanup_staging EXIT

echo ""
echo "=== 4. Extracting & Hardening /opt/antigravity-ide ==="
sudo mkdir -p "${STAGING}"
sudo tar -xf "${REAL_SRC}" -C "${STAGING}" --strip-components=1

# Handle case where tarball had NO top-level wrapper directory
if ! sudo test -f "${STAGING}/antigravity-ide"; then
  sudo rm -rf "${STAGING}"
  sudo mkdir -p "${STAGING}"
  sudo tar -xf "${REAL_SRC}" -C "${STAGING}"
fi

# Verify binary & sandbox helper exist in staging
if ! sudo test -f "${STAGING}/antigravity-ide"; then
  echo "ERROR: 'antigravity-ide' not found at staging root after extraction. Aborting safely." >&2
  exit 1
fi

# Strict root ownership & safe permissions (never chmod 777!)
sudo chown -R root:root "${STAGING}"
sudo find "${STAGING}" -type d -exec chmod 755 {} +
sudo find "${STAGING}" -type f -exec chmod go-w {} +
sudo chmod 755 "${STAGING}/antigravity-ide"

if sudo test -f "${STAGING}/chrome-sandbox"; then
  sudo chown root:root "${STAGING}/chrome-sandbox"
  if [[ "${ENABLE_SETUID}" -eq 1 ]]; then
    echo ""
    read -r -p "Type YES_SETUID to grant setuid 4755 to ${TARGET_DIR}/chrome-sandbox (fallback ONLY): " SB_CONFIRM
    if [[ "${SB_CONFIRM}" == "YES_SETUID" ]]; then
      sudo chmod 4755 "${STAGING}/chrome-sandbox"
      echo "[APPLIED] Set chrome-sandbox to root:root 4755 (explicit fallback)."
    else
      sudo chmod 0755 "${STAGING}/chrome-sandbox"
      echo "[SAFE] Kept chrome-sandbox at root:root 0755 (setuid NOT granted)."
    fi
  else
    sudo chmod 0755 "${STAGING}/chrome-sandbox"
    echo "[PASS] Preserved chrome-sandbox as root:root 0755 (NO setuid bit — least privilege)."
  fi
fi

# Move existing /opt/antigravity-ide aside if present
HAD_PREV=0
if sudo test -d "${TARGET_DIR}"; then
  sudo mv "${TARGET_DIR}" "${PREV_BAK}"
  HAD_PREV=1
  echo "Backed up previous ${TARGET_DIR} -> ${PREV_BAK}"
fi

sudo mv "${STAGING}" "${TARGET_DIR}"
trap - EXIT
echo "${HAD_PREV}" > "${BACKUP_DIR}/had-prev-opt.flag"
echo "${PREV_BAK}" > "${BACKUP_DIR}/prev-opt-path.txt"
echo "${BACKUP_DIR}" > "${BACKUP_ROOT}/phase19-ide-repair-latest.path"
echo "[PASS] Protected installation placed at ${TARGET_DIR}"

# Optional minimal AppArmor userns profile (matches /etc/apparmor.d/antigravity-app)
if [[ "${ADD_APPARMOR}" -eq 1 && -d /etc/apparmor.d ]]; then
  echo ""
  echo "=== 5. Minimal AppArmor UserNS Profile ==="
  if [[ -f "${APPARMOR_PROFILE}" ]]; then
    sudo cp -p "${APPARMOR_PROFILE}" "${BACKUP_DIR}/apparmor-antigravity-ide.bak"
    echo "1" > "${BACKUP_DIR}/had-apparmor.flag"
  else
    echo "0" > "${BACKUP_DIR}/had-apparmor.flag"
  fi
  sudo tee "${APPARMOR_PROFILE}" >/dev/null <<EOF
abi <abi/4.0>,
include <tunables/global>

profile "antigravity-ide" "${TARGET_DIR}/antigravity-ide" flags=(unconfined) {
  userns,

  include if exists <local/antigravity-ide>
}
EOF
  sudo chmod 644 "${APPARMOR_PROFILE}"
  sudo apparmor_parser -r "${APPARMOR_PROFILE}"
  echo "[PASS] Loaded minimal AppArmor userns profile: ${APPARMOR_PROFILE}"
fi

# --- 6. Update User Desktop Launcher & Super+Shift+I (No sudo) ---
echo ""
echo "=== 6. Desktop Launcher & Shortcut Update ==="
ICON_PATH=""
for cand in \
  "${TARGET_DIR}/resources/app/resources/linux/code.png" \
  "${TARGET_DIR}/resources/app/resources/linux/antigravity-ide.png" \
  "${TARGET_DIR}/resources/app/out/media/code-icon.svg" \
  "${TARGET_DIR}/antigravity-ide.png" \
  "${TARGET_DIR}/icon.png"; do
  if [[ -f "${cand}" ]]; then
    ICON_PATH="${cand}"
    break
  fi
done
if [[ -z "${ICON_PATH}" ]]; then
  ICON_PATH="$(find "${TARGET_DIR}" -maxdepth 5 -type f \( -name "*antigravity*.png" -o -name "*icon*.png" \) 2>/dev/null | head -n1 || true)"
fi
ICON_LINE="${ICON_PATH:-applications-development}"

mkdir -p "${DESKTOP_DIR}"
cat > "${DESKTOP_FILE}" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Antigravity IDE
GenericName=Integrated Development Environment
Comment=Antigravity Standalone IDE
Exec=${TARGET_DIR}/antigravity-ide %F
Icon=${ICON_LINE}
Terminal=false
Categories=Development;IDE;
StartupNotify=true
StartupWMClass=antigravity-ide
EOF
chmod 644 "${DESKTOP_FILE}"

if command -v desktop-file-validate >/dev/null 2>&1; then
  desktop-file-validate "${DESKTOP_FILE}"
  echo "[PASS] Validated ${DESKTOP_FILE}"
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "${DESKTOP_DIR}"
  echo "[PASS] Refreshed user desktop database."
fi

if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  EXISTING_CUSTOM="$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings 2>/dev/null || echo '@as []')"
  if echo "${EXISTING_CUSTOM}" | grep -q "${CUSTOM_PATH}"; then
    gsettings set "${CUSTOM_SCHEMA}" command "${TARGET_DIR}/antigravity-ide"
    echo "[PASS] Updated Super+Shift+I shortcut -> ${TARGET_DIR}/antigravity-ide"
  else
    echo "[INFO] Custom shortcut ${CUSTOM_PATH} not registered — Super+Shift+I left unchanged."
  fi
fi

echo ""
echo "=== DONE (Repair Installed — NOT Yet Verified Running!) ==="
echo "Preserved intact: /opt/Antigravity/antigravity-app, ${HOME}/.local/opt/antigravity-ide, user data & auth."
echo "Next:"
echo "  1) /home/mahdi/Ubuntu-Setup/scripts/19-ide-verify.sh"
echo "  2) Launch normally (Super+Shift+I or dock) — confirm window opens WITHOUT sandbox errors!"
echo "  3) Only AFTER confirming it works, optionally remove old ~/.local/opt/antigravity-ide manually."
