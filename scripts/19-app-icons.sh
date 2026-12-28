#!/usr/bin/env bash
# HellsKitchen OS — Phase 19B WhatsApp & Gemini Icon Correction
# Fixes generic browser-style icons on hellskitchen-whatsapp.desktop & hellskitchen-gemini.desktop.
# Uses verified local Papirus WhatsApp SVG (green) + official Google gstatic Gemini sparkle SVG.
#
# Strict Safety:
#   - Validates SVG/PNG content (rejects HTML, scripts, executables, non-image files).
#   - Unique XDG icon IDs under ~/.local/share/icons/hicolor/scalable/apps/ (or 256x256/apps/).
#   - Updates ONLY the Icon= line; preserves Exec, profile, auth, StartupWMClass, shortcuts, dock!
#   - Default: read-only preview. Explicit --apply required. NEVER runs as root/sudo.
#
# Usage:
#   ./19-app-icons.sh [--dry-run | --apply] [--whatsapp-file PATH] [--gemini-file PATH]
set -euo pipefail

DO_APPLY=0
WA_FILE=""
GEM_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --apply)          DO_APPLY=1; shift ;;
    --dry-run)        DO_APPLY=0; shift ;;
    --whatsapp-file)  WA_FILE="${2:-}"; shift 2 ;;
    --gemini-file)    GEM_FILE="${2:-}"; shift 2 ;;
    -h|--help)        sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "[PREVIEW/DRY-RUN] Zero changes will be made. Pass --apply to install icons & update Icon=."
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/phase19b-icons-${STAMP}"
PTR="${BACKUP_ROOT}/phase19b-icons-latest.path"

APP_DIR="${HOME}/.local/share/applications"
ICON_BASE="${HOME}/.local/share/icons/hicolor"
SCALABLE_DIR="${ICON_BASE}/scalable/apps"
PNG_DIR="${ICON_BASE}/256x256/apps"

# Verified official sources:
# 1. WhatsApp: locally installed Papirus-Dark/Papirus green speech-bubble SVG (zero network!)
LOCAL_WA_SVG="/usr/share/icons/Papirus/64x64/apps/whatsapp.svg"
# 2. Gemini: Google's official gstatic sparkle SVG (NOT Papirus's unrelated gemini.svg browser icon!)
GEMINI_URL="https://www.gstatic.com/lamda/images/gemini_sparkle_v002_d4735304ff6292a690345.svg"

validate_icon_file() {
  local path="$1"
  python3 - "${path}" <<'PY'
import os, sys
p = sys.argv[1]
if not os.path.isfile(p):
    raise SystemExit(f"File not found: {p}")
size = os.path.getsize(p)
if size < 64 or size > 2_000_000:
    raise SystemExit(f"Suspicious file size ({size} bytes): {p}")
data = open(p, "rb").read()
# Reject executables & HTML
if data.startswith((b"\x7fELF", b"#!", b"MZ")):
    raise SystemExit(f"REJECTED executable header: {p}")
head = data[:512].lstrip().lower()
if head.startswith((b"<!doctype html", b"<html")):
    raise SystemExit(f"REJECTED HTML page instead of icon image: {p}")
if data.startswith(b"\x89PNG\r\n\x1a\n"):
    print("png")
elif b"<svg" in data[:1024].lower():
    txt = data.decode("utf-8", errors="ignore").lower()
    if "<script" in txt or "javascript:" in txt:
        raise SystemExit(f"REJECTED unsafe SVG containing script content: {p}")
    print("svg")
else:
    raise SystemExit(f"REJECTED unrecognized image format (expected SVG or PNG): {p}")
PY
}

update_desktop_icon() {
  local desktop_path="$1" new_icon_val="$2"
  python3 - "${desktop_path}" "${new_icon_val}" <<'PY'
import sys
p, icon_val = sys.argv[1], sys.argv[2]
lines = open(p, encoding="utf-8").read().splitlines(True)
out, in_main, done = [], False, False
for line in lines:
    s = line.strip()
    if s == "[Desktop Entry]":
        in_main = True
    elif s.startswith("[") and s != "[Desktop Entry]":
        if in_main and not done:
            out.append(f"Icon={icon_val}\n")
            done = True
        in_main = False
    if in_main and line.startswith("Icon="):
        out.append(f"Icon={icon_val}\n")
        done = True
        continue
    out.append(line)
if in_main and not done:
    out.append(f"Icon={icon_val}\n")
open(p, "w", encoding="utf-8").writelines(out)
PY
}

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "=== 1. Resolve & Validate WhatsApp Icon ==="
WA_SRC=""
if [[ -n "${WA_FILE}" ]]; then
  WA_SRC="${WA_FILE}"
elif [[ -f "${LOCAL_WA_SVG}" ]]; then
  WA_SRC="${LOCAL_WA_SVG}"
fi
WA_EXT=""
if [[ -n "${WA_SRC}" && -f "${WA_SRC}" ]]; then
  WA_EXT="$(validate_icon_file "${WA_SRC}")"
  echo "[PASS] WhatsApp icon source verified (${WA_EXT}): ${WA_SRC}"
else
  echo "[WARN] No WhatsApp icon source found (expected ${LOCAL_WA_SVG} or --whatsapp-file)."
fi

echo ""
echo "=== 2. Resolve & Validate Google Gemini Icon ==="
GEM_SRC=""
GEM_EXT=""
if [[ -n "${GEM_FILE}" ]]; then
  GEM_SRC="${GEM_FILE}"
  GEM_EXT="$(validate_icon_file "${GEM_SRC}")"
  echo "[PASS] Gemini local icon verified (${GEM_EXT}): ${GEM_SRC}"
elif [[ "${DO_APPLY}" -eq 1 ]]; then
  DL_GEM="${TMP_DIR}/gemini.svg"
  if command -v curl >/dev/null 2>&1 && curl -fsSL --proto '=https' --tlsv1.2 --max-time 15 -o "${DL_GEM}" "${GEMINI_URL}"; then
    GEM_EXT="$(validate_icon_file "${DL_GEM}")"
    GEM_SRC="${DL_GEM}"
    echo "[PASS] Downloaded & verified official Google Gemini SVG from gstatic.com"
  else
    echo "[WARN] Could not download official Gemini SVG from ${GEMINI_URL}."
    echo "       You can provide a local file via: $0 --apply --gemini-file ~/Downloads/gemini.svg"
  fi
else
  echo "[DRY-RUN] Would download official HTTPS SVG: ${GEMINI_URL}"
  echo "          (NOT using Papirus's unrelated grey/orange 'gemini.svg' protocol browser icon!)"
fi

WA_DESKTOP="${APP_DIR}/hellskitchen-whatsapp.desktop"
GEM_DESKTOP="${APP_DIR}/hellskitchen-gemini.desktop"

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo ""
  echo "=== Planned Updates ==="
  [[ -n "${WA_EXT}" ]] && echo "  WhatsApp : install hellskitchen-whatsapp.${WA_EXT} -> update Icon=hellskitchen-whatsapp in ${WA_DESKTOP}"
  [[ -f "${GEM_DESKTOP}" ]] && echo "  Gemini   : install hellskitchen-gemini.svg (or supplied file) -> update Icon=hellskitchen-gemini in ${GEM_DESKTOP}"
  echo "  Preserved: Exec, StartupWMClass, browser profiles, auth, shortcuts, dock favorites."
  echo "[DRY-RUN] Complete."
  exit 0
fi

# Backup original launchers & any existing managed icons once
if [[ ! -f "${PTR}" ]]; then
  mkdir -p "${BACKUP_DIR}"
  for df in "${WA_DESKTOP}" "${GEM_DESKTOP}"; do
    [[ -e "${df}" || -L "${df}" ]] && cp -a "${df}" "${BACKUP_DIR}/"
  done
  for ic in "${SCALABLE_DIR}/hellskitchen-whatsapp.svg" "${PNG_DIR}/hellskitchen-whatsapp.png" \
            "${SCALABLE_DIR}/hellskitchen-gemini.svg" "${PNG_DIR}/hellskitchen-gemini.png"; do
    [[ -e "${ic}" || -L "${ic}" ]] && cp -a "${ic}" "${BACKUP_DIR}/"
  done
  echo "${BACKUP_DIR}" > "${PTR}"
  echo "Saved backup: ${BACKUP_DIR}"
fi

mkdir -p "${SCALABLE_DIR}" "${PNG_DIR}"

install_one() {
  local id="$1" src="$2" ext="$3" desktop="$4"
  local dest_dir="${SCALABLE_DIR}"
  [[ "${ext}" == "png" ]] && dest_dir="${PNG_DIR}"
  local dest="${dest_dir}/${id}.${ext}"
  cp "${src}" "${dest}"
  chmod 644 "${dest}"
  echo "[INSTALLED] ${dest}"
  if [[ -f "${desktop}" ]]; then
    update_desktop_icon "${desktop}" "${id}"
    if command -v desktop-file-validate >/dev/null 2>&1; then
      desktop-file-validate "${desktop}"
    fi
    echo "[UPDATED] Icon=${id} in ${desktop} (Exec/StartupWMClass preserved)"
  else
    echo "[WARN] Launcher not found: ${desktop} (icon installed for when it exists)."
  fi
}

[[ -n "${WA_SRC}" && -n "${WA_EXT}" ]] && install_one "hellskitchen-whatsapp" "${WA_SRC}" "${WA_EXT}" "${WA_DESKTOP}"
[[ -n "${GEM_SRC}" && -n "${GEM_EXT}" ]] && install_one "hellskitchen-gemini" "${GEM_SRC}" "${GEM_EXT}" "${GEM_DESKTOP}"

# Refresh icon & desktop caches using existing installed tools only
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${APP_DIR}" 2>/dev/null || true
if command -v gtk-update-icon-cache >/dev/null 2>&1 && [[ -f /usr/share/icons/hicolor/index.theme ]]; then
  cp -n /usr/share/icons/hicolor/index.theme "${ICON_BASE}/index.theme" 2>/dev/null || true
  gtk-update-icon-cache -f -t "${ICON_BASE}" >/dev/null 2>&1 || true
fi

echo ""
echo "Caches refreshed. Re-open Overview (Super+A) or log out/in once if GNOME caches old thumbnails."
echo "Note: On Wayland, Brave '--app=' windows may occasionally group under Brave's icon depending on WM class matching."
