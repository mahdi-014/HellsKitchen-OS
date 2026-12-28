#!/usr/bin/env bash
# HellsKitchen OS Recovery Module — Selective Config Restore from Portable Backup
# Default: read-only preview. Explicit --apply required.
# Hardware-specific hardware/monitors.xml is NEVER restored unless --include-monitors is passed!
# Validates archive safety (no path traversal, no absolute paths, no forbidden credential files).
set -euo pipefail

BACKUP=""
DO_APPLY=0
INCLUDE_MONITORS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --backup)           BACKUP="${2:-}"; shift 2 ;;
    --apply)            DO_APPLY=1; shift ;;
    --dry-run)          DO_APPLY=0; shift ;;
    --include-monitors) INCLUDE_MONITORS=1; shift ;;
    -h|--help)          sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

if [[ -z "${BACKUP}" ]]; then
  echo "ERROR: Pass --backup <portable-backup-dir-or-tar.gz>." >&2
  exit 1
fi

TMP_EX=""
SRC_DIR="${BACKUP}"
if [[ -f "${BACKUP}" ]]; then
  TMP_EX="$(mktemp -d)"
  trap 'rm -rf "${TMP_EX}"' EXIT
  # Validate tar safety before extracting
  python3 - "${BACKUP}" <<'PY'
import sys, tarfile
with tarfile.open(sys.argv[1], "r:*") as tf:
    for m in tf.getmembers():
        if m.name.startswith("/") or ".." in m.name.split("/"):
            raise SystemExit(f"Unsafe archive member: {m.name}")
        if (m.issym() or m.islnk()) and (m.linkname.startswith("/") or m.linkname.startswith("..")):
            raise SystemExit(f"Unsafe symlink in archive: {m.name} -> {m.linkname}")
PY
  tar -xf "${BACKUP}" -C "${TMP_EX}"
  # Handle single top-level wrapper folder
  SUB="$(find "${TMP_EX}" -mindepth 1 -maxdepth 1 -type d | head -n1)"
  SRC_DIR="${SUB:-${TMP_EX}}"
fi

if [[ ! -d "${SRC_DIR}" || ! -f "${SRC_DIR}/manifest.json" ]]; then
  echo "ERROR: Invalid portable backup (missing manifest.json): ${SRC_DIR}" >&2
  exit 1
fi

echo "[restore-config] Source: ${SRC_DIR} | Target HOME: ${HOME} | Mode: $([[ "${DO_APPLY}" -eq 1 ]] && echo 'APPLY' || echo 'DRY-RUN')"

copy_safe() {
  local rel="$1" dest="$2"
  local src="${SRC_DIR}/${rel}"
  [[ -e "${src}" ]] || return 0
  if [[ "${DO_APPLY}" -eq 0 ]]; then
    echo "  [DRY-RUN] ${rel} -> ${dest}"
  else
    mkdir -p "$(dirname "${dest}")"
    if [[ -d "${src}" ]]; then
      cp -rn "${src}/." "${dest}/"
    else
      cp -p "${src}" "${dest}"
    fi
    echo "  [RESTORED] ${rel} -> ${dest}"
  fi
}

copy_safe "configs/bookmarks"          "${HOME}/.config/gtk-3.0/bookmarks"
copy_safe "configs/starship.toml"      "${HOME}/.config/starship.toml"
copy_safe "configs/hellskitchen.zsh"   "${HOME}/.config/hellskitchen/hellskitchen.zsh"
copy_safe "configs/git/gitignore_global" "${HOME}/.config/git/ignore"
copy_safe "configs/git/templates"      "${HOME}/.config/hellskitchen/git-templates"
copy_safe "configs/ptyxis-palettes"    "${HOME}/.local/share/org.gnome.Ptyxis/palettes"
copy_safe "configs/icons"              "${HOME}/.local/share/icons/hicolor"
copy_safe "configs/ai-prompts"         "${HOME}/AI-Workspace/Prompts"
copy_safe "assets/wallpapers"          "${HOME}/.local/share/backgrounds/hellskitchen"

# Update live wallpaper URI to TARGET user's $HOME (never original username!)
WP_RESTORED="$(find "${HOME}/.local/share/backgrounds/hellskitchen" -maxdepth 1 -type f 2>/dev/null | head -n1 || true)"
if [[ "${DO_APPLY}" -eq 1 && -n "${WP_RESTORED}" && -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  WP_URI="$(python3 -c "import sys, urllib.parse; print('file://' + urllib.parse.quote(sys.argv[1], safe='/'))" "${WP_RESTORED}")"
  gsettings set org.gnome.desktop.background picture-uri "${WP_URI}"
  gsettings set org.gnome.desktop.background picture-uri-dark "${WP_URI}"
  echo "  [APPLIED] Updated wallpaper URI to target user path: ${WP_URI}"
fi

if [[ "${INCLUDE_MONITORS}" -eq 1 ]]; then
  copy_safe "hardware/monitors.xml"    "${HOME}/.config/monitors.xml"
else
  [[ -f "${SRC_DIR}/hardware/monitors.xml" ]] && echo "  [SKIP] hardware/monitors.xml (hardware-specific — pass --include-monitors ONLY on identical displays!)"
fi

echo "[restore-config] Note: Browser logins, GitHub auth, SSH keys & Brave PWAs are intentionally excluded and must be restored manually."
