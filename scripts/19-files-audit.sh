#!/usr/bin/env bash
# HellsKitchen OS — Phase 19C Read-Only Nautilus & Workspace Audit
# Zero sudo. Zero modifications. Never reads personal file contents.
# Saves report under /home/mahdi/Ubuntu-Setup/logs/.
set -uo pipefail

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
LOG_DIR="${REPO_ROOT}/logs"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase19c-files-audit-${STAMP}.txt"
mkdir -p "${LOG_DIR}"

{
  echo "============================================================"
  echo "HellsKitchen OS — Phase 19C File Manager & Workspace Audit"
  echo "============================================================"
  echo "DBUS_SESSION: $([[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] && echo 'present' || echo 'UNSET (live GSettings show defaults)')"

  echo ""
  echo "=== 1. Installed Versions ==="
  dpkg-query -W -f='  ${Package}: ${Version}\n' nautilus gnome-sushi 2>/dev/null || true

  echo ""
  echo "=== 2. Nautilus & GTK FileChooser Preferences ==="
  for pair in \
    "org.gnome.nautilus.preferences default-folder-viewer" \
    "org.gnome.nautilus.preferences default-sort-order" \
    "org.gnome.nautilus.preferences default-sort-in-reverse-order" \
    "org.gnome.nautilus.preferences click-policy" \
    "org.gnome.nautilus.preferences show-hidden-files" \
    "org.gnome.nautilus.preferences always-use-location-entry" \
    "org.gnome.nautilus.preferences show-delete-permanently" \
    "org.gnome.nautilus.preferences show-image-thumbnails" \
    "org.gnome.nautilus.preferences thumbnail-limit" \
    "org.gnome.nautilus.list-view default-visible-columns" \
    "org.gnome.nautilus.list-view use-tree-view" \
    "org.gtk.Settings.FileChooser sort-directories-first" \
    "org.gtk.gtk4.Settings.FileChooser sort-directories-first"; do
    sc="${pair%% *}"; k="${pair#* }"
    printf "  %-62s = %s\n" "${sc}.${k}" "$(gsettings get "${sc}" "${k}" 2>/dev/null || echo 'UNSUPPORTED')"
  done

  echo ""
  echo "=== 3. Per-Folder View Mode Capability Note ==="
  echo "  Nautilus 50 exposes ONLY global 'default-folder-viewer' in GSettings."
  echo "  Per-folder list-vs-icon view is NOT configurable via supported GSettings."
  echo "  Global view mode is NOT altered without explicit user approval."

  echo ""
  echo "=== 4. Existing GTK / Nautilus Sidebar Bookmarks ==="
  BM_FILE="${HOME}/.config/gtk-3.0/bookmarks"
  if [[ -f "${BM_FILE}" ]]; then
    echo "  File: ${BM_FILE}"
    sed 's/^/    /' "${BM_FILE}"
  else
    echo "  File: ${BM_FILE} (absent or empty — standard XDG locations only)"
  fi

  echo ""
  echo "=== 5. XDG User Directories ==="
  XDG_FILE="${HOME}/.config/user-dirs.dirs"
  if [[ -r "${XDG_FILE}" ]]; then
    grep -v '^#' "${XDG_FILE}" | grep -v '^$' | sed 's/^/  /'
  else
    echo "  ${XDG_FILE} (absent or unreadable in this context)"
  fi

  echo ""
  echo "=== 6. Workspace Directory Structure (Names Only — Zero File Contents Read) ==="
  for d in \
    "${HOME}/AI-Workspace" \
    "${HOME}/Development" \
    "${HOME}/Development/Academic" \
    "${HOME}/Development/Personal" \
    "${HOME}/Documents/Mahdi-Knowledge-Base"; do
    if [[ -d "${d}" ]]; then
      echo "  [EXISTS] ${d}"
      find "${d}" -maxdepth 1 -mindepth 1 -type d -printf "    - %f/\n" 2>/dev/null | sort | head -n 20 || true
    else
      echo "  [ABSENT] ${d} (bookmark will be skipped if missing)"
    fi
  done

  echo ""
  echo "Saved report: ${OUT}"
  echo "Zero settings, bookmarks, or files were modified."
} | tee "${OUT}"
