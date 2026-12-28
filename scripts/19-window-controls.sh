#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A: Premium Right-Side Coloured Window Controls
# Layout: :minimize,maximize,close (Yellow #FEBC2E, Green #28C840, Red #FF5F57 on RIGHT)
# Options:
#   --apply             Apply both position and GTK3/GTK4 colors
#   --position-only     Apply GNOME button-layout ONLY
#   --colors-only       Apply user-level GTK3/GTK4 CSS ONLY
#   --dry-run           Preview actions without modifying anything
# Default (no flag): read-only preview. NEVER runs as root/sudo.
set -euo pipefail

MODE="all"
DO_APPLY=0
DRY_RUN=0

for arg in "$@"; do
  case "${arg}" in
    --apply)         DO_APPLY=1 ;;
    --dry-run)       DRY_RUN=1 ;;
    --position-only) MODE="position" ;;
    --colors-only)   MODE="colors" ;;
    -h|--help)
      sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "Unknown option: ${arg}" >&2; exit 1 ;;
  esac
done

if [[ "${DO_APPLY}" -eq 0 ]]; then
  DRY_RUN=1
  echo "[PREVIEW/DRY-RUN] Use --apply to make changes (zero modifications performed)."
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
SRC_GTK3="${REPO_ROOT}/configs/window-controls/gtk3.css"
SRC_GTK4="${REPO_ROOT}/configs/window-controls/gtk4.css"

GTK3_DIR="${HOME}/.config/gtk-3.0"
GTK4_DIR="${HOME}/.config/gtk-4.0"
MANAGED_NAME="hellskitchen-window-controls.css"
MARK_START="/* >>> HellsKitchen Phase 19A Window Controls >>> */"
MARK_END="/* <<< HellsKitchen Phase 19A Window Controls <<< */"
IMPORT_LINE='@import url("hellskitchen-window-controls.css");'

TARGET_LAYOUT="':minimize,maximize,close'"

BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/phase19a-${STAMP}"

# Lightweight CSS brace/syntax sanity check.
validate_css() {
  python3 - "$1" <<'PY'
import sys
txt = open(sys.argv[1], encoding="utf-8").read()
# Strip /* ... */ comments
import re
clean = re.sub(r"/\*.*?\*/", "", txt, flags=re.S)
opens = clean.count("{")
closes = clean.count("}")
if opens == 0 or opens != closes:
    raise SystemExit(f"CSS brace mismatch in {sys.argv[1]}: open={opens}, close={closes}")
# Verify no forbidden global selectors
for bad in ("\nbutton {", "\nheaderbar {", "\nwindow {"):
    if bad in clean:
        raise SystemExit(f"Refusing broad global selector '{bad.strip()}' in {sys.argv[1]}")
print(f"[CSS OK] {sys.argv[1]} ({opens} rule blocks, strictly scoped)")
PY
}

if [[ "${MODE}" == "all" || "${MODE}" == "colors" ]]; then
  validate_css "${SRC_GTK3}"
  validate_css "${SRC_GTK4}"
fi

# --- COMPONENT A: Native GNOME Button Position ---
if [[ "${MODE}" == "all" || "${MODE}" == "position" ]]; then
  echo ""
  echo "=== Component A: Right-Side Window Button Layout ==="
  if [[ "${DRY_RUN}" -eq 0 && -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "ERROR: DBUS_SESSION_BUS_ADDRESS unset — run inside active GNOME Wayland session." >&2
    exit 1
  fi
  WRITABLE="$(gsettings writable org.gnome.desktop.wm.preferences button-layout 2>/dev/null || echo 'false')"
  if [[ "${WRITABLE}" != "true" ]]; then
    echo "ERROR: org.gnome.desktop.wm.preferences.button-layout is not writable!" >&2
    exit 1
  fi
  CUR_LAYOUT="$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null || echo '')"
  echo "Current layout : ${CUR_LAYOUT}"
  echo "Target layout  : ${TARGET_LAYOUT}"
  if [[ "${CUR_LAYOUT}" == "${TARGET_LAYOUT}" ]]; then
    echo "OK (already set): ${TARGET_LAYOUT}"
  elif [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] Would back up original button-layout and set ${TARGET_LAYOUT}"
  else
    PTR="${BACKUP_ROOT}/phase19a-position-latest.path"
    if [[ ! -f "${PTR}" ]]; then
      mkdir -p "${BACKUP_DIR}"
      ORIG_DCONF="$(dconf read /org/gnome/desktop/wm/preferences/button-layout 2>/dev/null || true)"
      if [[ -z "${ORIG_DCONF}" ]]; then
        printf 'UNSET\t%s\n' "${CUR_LAYOUT}" > "${BACKUP_DIR}/button-layout.tsv"
      else
        printf 'EXPLICIT\t%s\n' "${ORIG_DCONF}" > "${BACKUP_DIR}/button-layout.tsv"
      fi
      echo "${BACKUP_DIR}/button-layout.tsv" > "${PTR}"
      echo "Backed up original button-layout: ${BACKUP_DIR}/button-layout.tsv"
    fi
    gsettings set org.gnome.desktop.wm.preferences button-layout "${TARGET_LAYOUT}"
    echo "APPLIED: button-layout = ${TARGET_LAYOUT}"
  fi
fi

# --- COMPONENT B: Targeted User-Level GTK3 & GTK4 CSS ---
install_managed_css() {
  local ver="$1" dir="$2" src="$3"
  local managed="${dir}/${MANAGED_NAME}"
  local gtkcss="${dir}/gtk.css"
  local ptr="${BACKUP_ROOT}/phase19a-gtk${ver}-latest.path"

  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] GTK${ver}: Would install ${managed}"
    if [[ -L "${gtkcss}" ]]; then
      echo "[DRY-RUN] GTK${ver}: Note — existing gtk.css is a symlink ($(readlink "${gtkcss}")); will preserve!"
    elif [[ -f "${gtkcss}" ]]; then
      echo "[DRY-RUN] GTK${ver}: Would back up existing gtk.css and ensure managed @import block."
    else
      echo "[DRY-RUN] GTK${ver}: Would create gtk.css with isolated managed @import block."
    fi
    return 0
  fi

  mkdir -p "${dir}"

  # Save initial backup once (preserves original existence & symlink target).
  if [[ ! -f "${ptr}" ]]; then
    mkdir -p "${BACKUP_DIR}"
    local state_file="${BACKUP_DIR}/gtk${ver}.state"
    if [[ -L "${gtkcss}" ]]; then
      echo "SYMLINK" > "${state_file}"
      readlink "${gtkcss}" > "${BACKUP_DIR}/gtk${ver}.symlink"
    elif [[ -f "${gtkcss}" ]]; then
      echo "FILE" > "${state_file}"
      cp -p "${gtkcss}" "${BACKUP_DIR}/gtk${ver}.css.orig"
    else
      echo "ABSENT" > "${state_file}"
    fi
    echo "${BACKUP_DIR}" > "${ptr}"
    echo "Backed up GTK${ver} state: ${state_file}"
  fi

  cp "${src}" "${managed}"
  chmod 644 "${managed}"

  if [[ -f "${gtkcss}" ]] && grep -qF "${MARK_START}" "${gtkcss}"; then
    echo "OK (already imported): GTK${ver} ${gtkcss}"
  else
    {
      [[ -f "${gtkcss}" && -s "${gtkcss}" ]] && echo ""
      echo "${MARK_START}"
      echo "${IMPORT_LINE}"
      echo "${MARK_END}"
    } >> "${gtkcss}"
    echo "APPLIED: Added isolated @import block to GTK${ver} ${gtkcss}"
  fi
}

if [[ "${MODE}" == "all" || "${MODE}" == "colors" ]]; then
  echo ""
  echo "=== Component B: Targeted GTK3 & GTK4 Window Control CSS ==="
  install_managed_css "3" "${GTK3_DIR}" "${SRC_GTK3}"
  install_managed_css "4" "${GTK4_DIR}" "${SRC_GTK4}"
fi

echo ""
if [[ "${DRY_RUN}" -eq 0 ]]; then
  echo "Done! Close and reopen running GTK apps (Files, Ptyxis, Settings, Text Editor) to see updated colors."
  echo "Note: Do NOT claim visual success until verified with your own eyes/screenshot."
fi
echo "Next: /home/mahdi/Ubuntu-Setup/scripts/19-window-controls-verify.sh"
