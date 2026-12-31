#!/usr/bin/env bash
# HellsKitchen OS 2.0 — Modular User-Level Installer (Dry-Run by Default!)
# ZERO root/sudo execution. ZERO hardcoded user home paths.
# Preserves all existing HellsKitchen features, keybindings, dock favorites,
# tilingshell layouts, hk-placement@local, hk-display-switch, Wi-Fi, audio & security.
#
# Usage:
#   ./scripts/install.sh [options]
#
# Options:
#   --dry-run             Preview all actions without changing anything (DEFAULT)
#   --apply               Apply changes to the active user environment
#   --component <name>    all | tokens | themes | icons | desktop | gtk | wallpapers | bin | launchers | mode
#   --mode <name>         Initial hk-mode profile: balanced (default) | premium | performance
#   --theme <name>        Initial hk-theme: dark (default) | light
#   --no-lockscreen       Keep lockscreen blur disabled
#   --status              Show current v2 installation status
#   -h, --help            Show help
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"
XDG_DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
XDG_STATE_HOME="${XDG_STATE_HOME:-${HOME}/.local/state}"
BIN_DIR="${HK_BIN_DIR:-${HOME}/.local/bin}"

HK_DATA="${XDG_DATA_HOME}/hellskitchen-v2"
HK_STATE="${XDG_STATE_HOME}/hellskitchen-v2"
THEMES_DIR="${XDG_DATA_HOME}/themes"
APPS_DIR="${XDG_DATA_HOME}/applications"
GTK3_DIR="${XDG_CONFIG_HOME}/gtk-3.0"
GTK4_DIR="${XDG_CONFIG_HOME}/gtk-4.0"

DO_APPLY=0
DO_STATUS=0
COMPONENT="all"
INIT_MODE="balanced"
INIT_THEME="dark"
NO_LOCKSCREEN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DO_APPLY=0 ;;
    --apply) DO_APPLY=1 ;;
    --status) DO_STATUS=1 ;;
    --no-lockscreen) NO_LOCKSCREEN=1 ;;
    --component)
      shift
      COMPONENT="${1:-}"
      ;;
    --mode)
      shift
      INIT_MODE="${1:-}"
      ;;
    --theme)
      shift
      INIT_THEME="${1:-}"
      ;;
    -h|--help)
      sed -n '2,18p' "$0"
      exit 0
      ;;
    *)
      echo "ERROR: Unknown option '$1'" >&2
      exit 1
      ;;
  esac
  shift
done

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run install.sh as root or with sudo." >&2
  exit 1
fi

case "${COMPONENT}" in
  all|tokens|themes|icons|desktop|gtk|wallpapers|bin|launchers|mode) ;;
  *) echo "ERROR: Invalid --component '${COMPONENT}'" >&2; exit 1 ;;
esac

case "${INIT_MODE}" in
  premium|balanced|performance) ;;
  *) echo "ERROR: Invalid --mode '${INIT_MODE}'" >&2; exit 1 ;;
esac

case "${INIT_THEME}" in
  dark|light) ;;
  *) echo "ERROR: Invalid --theme '${INIT_THEME}'" >&2; exit 1 ;;
esac

USER_THEME_UUID="user-theme@gnome-shell-extensions.gcampax.github.com"

has_user_theme_ext() {
  [[ -d "${XDG_DATA_HOME}/gnome-shell/extensions/${USER_THEME_UUID}" || \
     -d "/usr/share/gnome-shell/extensions/${USER_THEME_UUID}" ]]
}

show_status() {
  echo "=== HellsKitchen OS 2.0 Installation Status ==="
  echo "Data dir        : ${HK_DATA} ($([[ -d "${HK_DATA}" ]] && echo installed || echo absent))"
  echo "Dark theme      : ${THEMES_DIR}/HellsKitchen-Glass-Dark ($([[ -f "${THEMES_DIR}/HellsKitchen-Glass-Dark/gnome-shell/gnome-shell.css" ]] && echo installed || echo absent))"
  echo "Light theme     : ${THEMES_DIR}/HellsKitchen-Glass-Light ($([[ -f "${THEMES_DIR}/HellsKitchen-Glass-Light/gnome-shell/gnome-shell.css" ]] && echo installed || echo absent))"
  echo "user-theme ext  : $(has_user_theme_ext && echo present || echo 'MISSING (install gnome-shell-extension-user-theme)')"
  echo "hk-mode         : ${BIN_DIR}/hk-mode ($([[ -x "${BIN_DIR}/hk-mode" ]] && echo installed || echo absent))"
  echo "hk-theme        : ${BIN_DIR}/hk-theme ($([[ -x "${BIN_DIR}/hk-theme" ]] && echo installed || echo absent))"
  echo "GTK3 managed    : ${GTK3_DIR}/gtk.css ($([[ -f "${GTK3_DIR}/gtk.css" ]] && grep -q 'hellskitchen-v2-managed' "${GTK3_DIR}/gtk.css" && echo managed || echo 'unmanaged/absent'))"
  echo "GTK4 managed    : ${GTK4_DIR}/gtk.css ($([[ -f "${GTK4_DIR}/gtk.css" ]] && grep -q 'hellskitchen-v2-managed' "${GTK4_DIR}/gtk.css" && echo managed || echo 'unmanaged/absent'))"
  echo "Install manifest: ${HK_STATE}/install-manifest.tsv ($([[ -f "${HK_STATE}/install-manifest.tsv" ]] && echo present || echo absent))"
  if [[ -x "${BIN_DIR}/hk-mode" ]]; then
    echo "--- Live Mode ---"
    "${BIN_DIR}/hk-mode" status 2>/dev/null || true
  fi
  if [[ -x "${BIN_DIR}/hk-theme" ]]; then
    echo "--- Live Theme ---"
    "${BIN_DIR}/hk-theme" status 2>/dev/null || true
  fi
}

if [[ "${DO_STATUS}" -eq 1 ]]; then
  show_status
  exit 0
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
MANIFEST="${HK_STATE}/install-manifest.tsv"
FILE_BACKUP_DIR="${HK_STATE}/install-backups/${STAMP}"
DCONF_BASELINE="${HK_STATE}/pre-install-dconf.tsv"

init_manifest() {
  [[ "${DO_APPLY}" -eq 1 ]] || return 0
  mkdir -p "${HK_STATE}" "${FILE_BACKUP_DIR}"
  if [[ ! -f "${MANIFEST}" ]]; then
    {
      echo "# HellsKitchen OS 2.0 Install Manifest"
      echo "# Format: TYPE(CREATED|REPLACED)<TAB>DEST_PATH<TAB>BACKUP_PATH"
    } > "${MANIFEST}"
  fi
}

record_and_copy() {
  local src="$1" dst="$2" mode="${3:-0644}"
  if [[ "${DO_APPLY}" -eq 0 ]]; then
    local act="CREATE"
    [[ -e "${dst}" || -L "${dst}" ]] && act="REPLACE"
    echo "[DRY-RUN] ${act}: ${dst} <- ${src}"
    return 0
  fi

  mkdir -p "$(dirname "${dst}")"
  if ! grep -qF $'\t'"${dst}"$'\t' "${MANIFEST}" 2>/dev/null; then
    if [[ -e "${dst}" || -L "${dst}" ]]; then
      local rel="${dst#/}"
      local bak="${FILE_BACKUP_DIR}/${rel}"
      mkdir -p "$(dirname "${bak}")"
      cp -a "${dst}" "${bak}"
      printf 'REPLACED\t%s\t%s\n' "${dst}" "${bak}" >> "${MANIFEST}"
    else
      printf 'CREATED\t%s\t-\n' "${dst}" >> "${MANIFEST}"
    fi
  fi
  cp -a "${src}" "${dst}"
  chmod "${mode}" "${dst}"
  echo "[OK] ${dst}"
}

snapshot_dconf_key() {
  local schema="$1" key="$2" ext_uuid="${3:-}"
  [[ "${DO_APPLY}" -eq 1 ]] || return 0
  if [[ ! -f "${DCONF_BASELINE}" ]]; then
    {
      echo "# HellsKitchen OS 2.0 Pre-Install DConf Baseline (${STAMP})"
      echo "# Format: SCHEMA<TAB>KEY<TAB>MODE(EXPLICIT|UNSET)<TAB>VALUE"
    } > "${DCONF_BASELINE}"
  fi
  if grep -qF "${schema}"$'\t'"${key}"$'\t' "${DCONF_BASELINE}" 2>/dev/null; then
    return 0
  fi

  local gs_cmd=(gsettings)
  if [[ -n "${ext_uuid}" ]]; then
    for d in "${XDG_DATA_HOME}/gnome-shell/extensions/${ext_uuid}/schemas" \
             "/usr/share/gnome-shell/extensions/${ext_uuid}/schemas"; do
      if [[ -f "${d}/gschemas.compiled" ]]; then
        gs_cmd=(gsettings --schemadir "${d}")
        break
      fi
    done
  fi
  "${gs_cmd[@]}" list-keys "${schema}" 2>/dev/null | grep -qx "${key}" || return 0

  local path="/$(echo "${schema}" | tr '.' '/')/${key}"
  local dc cur
  dc="$(dconf read "${path}" 2>/dev/null || true)"
  if [[ -z "${dc}" ]]; then
    cur="$("${gs_cmd[@]}" get "${schema}" "${key}" 2>/dev/null || echo "")"
    printf '%s\t%s\tUNSET\t%s\n' "${schema}" "${key}" "${cur}" >> "${DCONF_BASELINE}"
  else
    printf '%s\t%s\tEXPLICIT\t%s\n' "${schema}" "${key}" "${dc}" >> "${DCONF_BASELINE}"
  fi
}

should_run() {
  [[ "${COMPONENT}" == "all" || "${COMPONENT}" == "$1" ]]
}

echo "=== HellsKitchen OS 2.0 Installer ==="
echo "Mode          : $([[ "${DO_APPLY}" -eq 1 ]] && echo 'APPLY' || echo 'DRY-RUN (no changes written)')"
echo "Component     : ${COMPONENT}"
echo "Initial theme : ${INIT_THEME}"
echo "Initial mode  : ${INIT_MODE}"
echo "Lockscreen    : $([[ "${NO_LOCKSCREEN}" -eq 1 ]] && echo 'blur skipped' || echo 'glass enabled (in balanced/premium)')"
echo "Target HOME   : ${HOME}"
echo ""

if ! has_user_theme_ext; then
  echo "[DEP] Optional/core dependency missing: ${USER_THEME_UUID}"
  echo "      Install from official Ubuntu repos (requires your approval):"
  echo "        sudo apt install gnome-shell-extension-user-theme"
  echo ""
fi

init_manifest

# 1. Design tokens & profiles
if should_run tokens; then
  echo "--- Component: tokens & profiles ---"
  for f in "${REPO_ROOT}/design-tokens/"*; do
    [[ -f "${f}" ]] && record_and_copy "${f}" "${HK_DATA}/design-tokens/$(basename "${f}")" 0644
  done
  for f in "${REPO_ROOT}/profiles/"*.conf; do
    [[ -f "${f}" ]] && record_and_copy "${f}" "${HK_DATA}/profiles/$(basename "${f}")" 0644
  done
fi

# 2. GNOME Shell User Themes (Dark + Light)
if should_run themes; then
  echo "--- Component: themes ---"
  for t in HellsKitchen-Glass-Dark HellsKitchen-Glass-Light; do
    record_and_copy "${REPO_ROOT}/themes/${t}/index.theme" "${THEMES_DIR}/${t}/index.theme" 0644
    record_and_copy "${REPO_ROOT}/themes/${t}/gnome-shell/gnome-shell.css" "${THEMES_DIR}/${t}/gnome-shell/gnome-shell.css" 0644
  done
fi

# 2b. Unified HellsKitchen Icon System (Dark + Light, inherits WhiteSur)
if should_run icons; then
  echo "--- Component: icons ---"
  ICONS_ROOT="${XDG_DATA_HOME}/icons"
  for itheme in HellsKitchen-Icons-Dark HellsKitchen-Icons-Light; do
    src_theme="${REPO_ROOT}/icons/${itheme}"
    [[ -d "${src_theme}" ]] || continue
    record_and_copy "${src_theme}/index.theme" "${ICONS_ROOT}/${itheme}/index.theme" 0644
    for svg in "${src_theme}/apps/scalable/"*.svg; do
      [[ -e "${svg}" || -L "${svg}" ]] || continue
      bn="$(basename "${svg}")"
      if [[ -L "${svg}" ]]; then
        if [[ "${DO_APPLY}" -eq 0 ]]; then
          echo "[DRY-RUN] SYMLINK: ${ICONS_ROOT}/${itheme}/apps/scalable/${bn} -> $(readlink "${svg}")"
        else
          mkdir -p "${ICONS_ROOT}/${itheme}/apps/scalable"
          if ! grep -qF $'\t'"${ICONS_ROOT}/${itheme}/apps/scalable/${bn}"$'\t' "${MANIFEST}" 2>/dev/null; then
            printf 'CREATED\t%s\t-\n' "${ICONS_ROOT}/${itheme}/apps/scalable/${bn}" >> "${MANIFEST}"
          fi
          ln -sfn "$(readlink "${svg}")" "${ICONS_ROOT}/${itheme}/apps/scalable/${bn}"
        fi
      else
        record_and_copy "${svg}" "${ICONS_ROOT}/${itheme}/apps/scalable/${bn}" 0644
      fi
    done
    if [[ "${DO_APPLY}" -eq 1 ]] && command -v gtk-update-icon-cache >/dev/null 2>&1; then
      gtk-update-icon-cache -f -t "${ICONS_ROOT}/${itheme}" >/dev/null 2>&1 || true
      echo "[OK] Icon cache refreshed: ${itheme}"
    fi
  done
fi

# 2c. Non-destructive user-level .desktop overrides (fixes Snap abs-paths, missing icons & truncated names)
if should_run desktop; then
  echo "--- Component: desktop ---"
  if [[ -f "${SCRIPT_DIR}/patch-desktop-entries.py" ]]; then
    if [[ "${DO_APPLY}" -eq 1 ]]; then
      python3 "${SCRIPT_DIR}/patch-desktop-entries.py" --apply --manifest "${MANIFEST}" --backup-dir "${FILE_BACKUP_DIR}"
      command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "${APPS_DIR}" >/dev/null 2>&1 || true
    else
      python3 "${SCRIPT_DIR}/patch-desktop-entries.py" --dry-run
    fi
  fi
fi

# 3. GTK3 & GTK4 minimal solid-interior stylesheets
if should_run gtk; then
  echo "--- Component: gtk ---"
  for v in gtk-3.0 gtk-4.0; do
    for css in "${REPO_ROOT}/gtk/${v}/"*.css; do
      [[ -f "${css}" ]] && record_and_copy "${css}" "${HK_DATA}/gtk/${v}/$(basename "${css}")" 0644
    done
  done
fi

# 4. Original 4K Wallpapers
if should_run wallpapers; then
  echo "--- Component: wallpapers ---"
  for img in "${REPO_ROOT}/wallpapers/"*.png; do
    [[ -f "${img}" ]] && record_and_copy "${img}" "${HK_DATA}/wallpapers/$(basename "${img}")" 0644
  done
fi

# 5. Native utilities (hk-mode, hk-theme, hk-theme-watch)
if should_run bin; then
  echo "--- Component: bin ---"
  record_and_copy "${REPO_ROOT}/bin/hk-mode" "${BIN_DIR}/hk-mode" 0755
  record_and_copy "${REPO_ROOT}/bin/hk-theme" "${BIN_DIR}/hk-theme" 0755
  record_and_copy "${REPO_ROOT}/bin/hk-theme-watch" "${BIN_DIR}/hk-theme-watch" 0755
  if [[ "${DO_APPLY}" -eq 1 ]] && command -v systemctl >/dev/null 2>&1 && [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    WATCH_UNIT="${XDG_CONFIG_HOME}/systemd/user/hk-theme-watch.service"
    mkdir -p "$(dirname "${WATCH_UNIT}")"
    cat > "${WATCH_UNIT}" <<EOF
[Unit]
Description=HellsKitchen OS 2.0 Event-Driven Light/Dark Theme Sync
PartOf=graphical-session.target
After=graphical-session.target

[Service]
ExecStart=${BIN_DIR}/hk-theme-watch
Restart=on-failure
RestartSec=3

[Install]
WantedBy=graphical-session.target
EOF
    systemctl --user daemon-reload >/dev/null 2>&1 || true
    systemctl --user enable --now hk-theme-watch.service >/dev/null 2>&1 || true
    echo "[OK] Enabled hk-theme-watch.service (event-driven theme sync)"
  fi
fi

# 6. Desktop launchers (substitute absolute user BIN_DIR so GNOME finds them without custom PATH)
if should_run launchers; then
  echo "--- Component: launchers ---"
  tmp_launch="$(mktemp -d)"
  trap 'rm -rf "${tmp_launch}"' EXIT
  for d in "${REPO_ROOT}/applications/"*.desktop; do
    [[ -f "${d}" ]] || continue
    base="$(basename "${d}")"
    sed -e "s|^Exec=hk-theme|Exec=${BIN_DIR}/hk-theme|" \
        -e "s|^Exec=hk-mode|Exec=${BIN_DIR}/hk-mode|" \
        "${d}" > "${tmp_launch}/${base}"
    record_and_copy "${tmp_launch}/${base}" "${APPS_DIR}/${base}" 0644
  done
fi

# 7. Apply live GSettings (mode, theme, user-theme enablement) — ONLY when --apply
if [[ "${DO_APPLY}" -eq 1 ]]; then
  if should_run themes || should_run mode || should_run all; then
    snapshot_dconf_key org.gnome.desktop.interface color-scheme
    snapshot_dconf_key org.gnome.desktop.interface gtk-theme
    snapshot_dconf_key org.gnome.desktop.interface icon-theme
    snapshot_dconf_key org.gnome.desktop.interface accent-color
    snapshot_dconf_key org.gnome.desktop.interface enable-animations
    snapshot_dconf_key org.gnome.desktop.background picture-uri
    snapshot_dconf_key org.gnome.desktop.background picture-uri-dark
    snapshot_dconf_key org.gnome.desktop.screensaver picture-uri
    snapshot_dconf_key org.gnome.shell.extensions.user-theme name "${USER_THEME_UUID}"
    snapshot_dconf_key org.gnome.shell enabled-extensions
    snapshot_dconf_key org.gnome.shell.extensions.tilingshell enable-blur-selected-tilepreview "tilingshell@ferrarodomenico.com"
    snapshot_dconf_key org.gnome.shell.extensions.tilingshell enable-blur-snap-assistant "tilingshell@ferrarodomenico.com"
    snapshot_dconf_key org.gnome.shell.extensions.blur-my-shell.lockscreen blur "blur-my-shell@aunetx"
  fi

  if should_run themes && has_user_theme_ext; then
    if command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions enable "${USER_THEME_UUID}" >/dev/null 2>&1; then
      echo "[OK] Enabled ${USER_THEME_UUID}"
    else
      # Newly installed system extensions require a GNOME Shell restart/re-login to be scanned.
      # Add UUID cleanly to enabled-extensions without disturbing existing entries so it loads on next login.
      UPDATED_EXTS="$(python3 - "${USER_THEME_UUID}" "$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null || echo '[]')" <<'PY'
import ast, sys
uuid = sys.argv[1]
raw = sys.argv[2].strip()
if raw.startswith("@as "):
    raw = raw[4:].strip()
try:
    arr = list(ast.literal_eval(raw))
except Exception:
    arr = []
if uuid not in arr:
    arr.append(uuid)
print(arr)
PY
)"
      gsettings set org.gnome.shell enabled-extensions "${UPDATED_EXTS}"
      echo "[OK] Queued ${USER_THEME_UUID} in enabled-extensions (log out and back in once to activate)"
    fi
  fi

  if should_run mode || [[ "${COMPONENT}" == "all" ]]; then
    if [[ -x "${BIN_DIR}/hk-mode" ]]; then
      "${BIN_DIR}/hk-mode" "${INIT_MODE}"
      if [[ "${NO_LOCKSCREEN}" -eq 1 ]]; then
        BMS_SCHEMAS="${XDG_DATA_HOME}/gnome-shell/extensions/blur-my-shell@aunetx/schemas"
        if [[ -f "${BMS_SCHEMAS}/gschemas.compiled" ]]; then
          gsettings --schemadir "${BMS_SCHEMAS}" set org.gnome.shell.extensions.blur-my-shell.lockscreen blur false
          echo "[OK] Lockscreen blur disabled (--no-lockscreen)"
        fi
      fi
    fi
  fi

  if should_run themes || should_run gtk || should_run wallpapers || [[ "${COMPONENT}" == "all" ]]; then
    if [[ -x "${BIN_DIR}/hk-theme" ]]; then
      "${BIN_DIR}/hk-theme" "${INIT_THEME}"
    fi
  fi

  # Also remember pre-install state in case rollback.sh --scoped runs later
  printf 'INSTALLED_AT=%s\nINIT_MODE=%s\nINIT_THEME=%s\nNO_LOCKSCREEN=%s\n' \
    "${STAMP}" "${INIT_MODE}" "${INIT_THEME}" "${NO_LOCKSCREEN}" > "${HK_STATE}/install.env"
  echo ""
  echo "[DONE] HellsKitchen OS 2.0 applied (component=${COMPONENT})."
  echo "Verify : ${SCRIPT_DIR}/verify.sh"
  echo "Undo   : ${SCRIPT_DIR}/rollback.sh --scoped"
else
  echo ""
  echo "[DRY-RUN] Preview complete — zero files or settings were modified."
  echo "Apply with: ${SCRIPT_DIR}/install.sh --apply"
fi
