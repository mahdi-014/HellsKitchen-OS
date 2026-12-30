#!/usr/bin/env bash
# HellsKitchen OS 2.0 — Isolated Sandbox Test Suite
# Tests install.sh (--dry-run, --apply, idempotency), hk-mode, hk-theme, and rollback.sh (--scoped)
# inside an isolated temp HOME with mock gsettings/dconf/gnome-extensions binaries.
# ZERO impact on real user HOME or live GNOME session.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
V2_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

FAKE_HOME="${TMP}/home"
MOCK_BIN="${TMP}/mock-bin"
STATE_DB="${TMP}/mock-gsettings.db"
mkdir -p "${FAKE_HOME}/.local/share/icons/WhiteSur-dark" \
         "${FAKE_HOME}/.local/share/icons/WhiteSur-light" \
         "${FAKE_HOME}/.local/share/gnome-shell/extensions/user-theme@gnome-shell-extensions.gcampax.github.com/schemas" \
         "${FAKE_HOME}/.config/gtk-3.0" \
         "${FAKE_HOME}/.config/gtk-4.0" \
         "${MOCK_BIN}"
touch "${FAKE_HOME}/.local/share/icons/WhiteSur-dark/index.theme" \
      "${FAKE_HOME}/.local/share/icons/WhiteSur-light/index.theme" \
      "${FAKE_HOME}/.local/share/gnome-shell/extensions/user-theme@gnome-shell-extensions.gcampax.github.com/schemas/gschemas.compiled" \
      "${STATE_DB}"
echo "original-user-gtk3" > "${FAKE_HOME}/.config/gtk-3.0/bookmarks"

# Mock gsettings backed by a flat TSV file
cat > "${MOCK_BIN}/gsettings" <<'EOF'
#!/usr/bin/env bash
DB="${MOCK_GS_DB}"
if [[ "${1:-}" == "--schemadir" ]]; then shift 2; fi
cmd="${1:-}"; schema="${2:-}"; key="${3:-}"; val="${4:-}"
case "${cmd}" in
  list-keys)
    cat <<KEYS
color-scheme
gtk-theme
icon-theme
accent-color
enable-animations
picture-uri
picture-uri-dark
name
enabled-extensions
blur
static-blur
pipeline
pipeline-auto-mode
pipeline-dark
pipeline-light
corner-radius
rounded-corners
override-background
override-background-dynamically
override-background-dynamically-mode
unblur-in-overview
show-border
show-shadow
preserve-shell-theme
style-panel
style-dash-to-dock
style-popup
style-components
style-dialogs
override-overview-component-style
blur-quick-settings
blur-submenus
blur-calendar
blur-notifications
blur-menus
blur-osds
blur-switchers
blur-dialogs
blur-behind-dialogs
blur-candidates
blur-resize-popups
blur-screenshot
blur-keyboard
blur-behind-folders
enable-blur-selected-tilepreview
enable-blur-snap-assistant
KEYS
    ;;
  get)
    awk -F'\t' -v s="${schema}" -v k="${key}" '$1==s && $2==k {print $3; found=1} END {if(!found) print "''"}' "${DB}"
    ;;
  set)
    grep -vF "${schema}"$'\t'"${key}"$'\t' "${DB}" > "${DB}.tmp" || true
    printf '%s\t%s\t%s\n' "${schema}" "${key}" "${val}" >> "${DB}.tmp"
    mv -f "${DB}.tmp" "${DB}"
    ;;
  reset)
    grep -vF "${schema}"$'\t'"${key}"$'\t' "${DB}" > "${DB}.tmp" || true
    mv -f "${DB}.tmp" "${DB}"
    ;;
esac
EOF
cat > "${MOCK_BIN}/dconf" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
cat > "${MOCK_BIN}/gnome-extensions" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
chmod +x "${MOCK_BIN}/gsettings" "${MOCK_BIN}/dconf" "${MOCK_BIN}/gnome-extensions"

PASS=0
FAIL=0
assert() {
  if "$@"; then
    echo "[PASS] $*"
    PASS=$((PASS + 1))
  else
    echo "[FAIL] $*"
    FAIL=$((FAIL + 1))
  fi
}

export HOME="${FAKE_HOME}"
export XDG_CONFIG_HOME="${FAKE_HOME}/.config"
export XDG_DATA_HOME="${FAKE_HOME}/.local/share"
export XDG_STATE_HOME="${FAKE_HOME}/.local/state"
export MOCK_GS_DB="${STATE_DB}"
export PATH="${MOCK_BIN}:${PATH}"

# 1. Dry-run creates zero files
bash "${SCRIPT_DIR}/install.sh" --dry-run >/dev/null
assert test ! -e "${FAKE_HOME}/.local/bin/hk-mode"
assert test ! -e "${FAKE_HOME}/.local/share/hellskitchen-v2"

# 2. Apply installs cleanly
bash "${SCRIPT_DIR}/install.sh" --apply --mode balanced --theme dark >/dev/null
assert test -x "${FAKE_HOME}/.local/bin/hk-mode"
assert test -x "${FAKE_HOME}/.local/bin/hk-theme"
assert test -f "${FAKE_HOME}/.local/share/themes/HellsKitchen-Glass-Dark/gnome-shell/gnome-shell.css"
assert test -f "${FAKE_HOME}/.local/share/themes/HellsKitchen-Glass-Light/gnome-shell/gnome-shell.css"
assert test -f "${FAKE_HOME}/.local/share/icons/HellsKitchen-Icons-Dark/index.theme"
assert test -f "${FAKE_HOME}/.local/share/icons/HellsKitchen-Icons-Light/index.theme"
assert test -f "${FAKE_HOME}/.local/share/icons/HellsKitchen-Icons-Dark/apps/scalable/hk-mode-premium.svg"
assert test -f "${FAKE_HOME}/.local/share/hellskitchen-v2/wallpapers/hellskitchen-obsidian-glass-4k.png"
assert test -f "${FAKE_HOME}/.local/share/hellskitchen-v2/wallpapers/hellskitchen-frosted-pearl-4k.png"
assert test -f "${FAKE_HOME}/.config/gtk-4.0/gtk.css"
assert grep -q "Exec=${FAKE_HOME}/.local/bin/hk-theme toggle" "${FAKE_HOME}/.local/share/applications/hk-theme-toggle.desktop"

# 3. Idempotency: re-applying keeps manifest clean and succeeds
MANIFEST_LINES_1="$(wc -l < "${FAKE_HOME}/.local/state/hellskitchen-v2/install-manifest.tsv")"
bash "${SCRIPT_DIR}/install.sh" --apply --mode balanced --theme dark >/dev/null
MANIFEST_LINES_2="$(wc -l < "${FAKE_HOME}/.local/state/hellskitchen-v2/install-manifest.tsv")"
assert test "${MANIFEST_LINES_1}" -eq "${MANIFEST_LINES_2}"

# 4. Mode switching: premium -> performance -> balanced -> restore
"${FAKE_HOME}/.local/bin/hk-mode" premium >/dev/null
assert grep -q "premium" "${FAKE_HOME}/.local/state/hellskitchen-v2/current-mode"
"${FAKE_HOME}/.local/bin/hk-mode" performance >/dev/null
assert grep -q $'org.gnome.desktop.interface\tenable-animations\tfalse' "${STATE_DB}"
assert grep -q $'org.gnome.shell.extensions.tilingshell\tenable-blur-selected-tilepreview\tfalse' "${STATE_DB}"
"${FAKE_HOME}/.local/bin/hk-mode" balanced >/dev/null
assert grep -q $'org.gnome.desktop.interface\tenable-animations\ttrue' "${STATE_DB}"
assert grep -q $'org.gnome.shell.extensions.blur-my-shell.panel\tstatic-blur\ttrue' "${STATE_DB}"
"${FAKE_HOME}/.local/bin/hk-mode" restore >/dev/null
assert test ! -e "${FAKE_HOME}/.local/state/hellskitchen-v2/current-mode"
"${FAKE_HOME}/.local/bin/hk-mode" balanced >/dev/null

# 5. Theme switching: light -> toggle (dark) -> toggle (light) -> status
"${FAKE_HOME}/.local/bin/hk-theme" light >/dev/null
assert grep -q $'org.gnome.desktop.interface\tcolor-scheme\tprefer-light' "${STATE_DB}"
assert grep -q "hellskitchen-light.css" "${FAKE_HOME}/.config/gtk-4.0/gtk.css"
"${FAKE_HOME}/.local/bin/hk-theme" toggle >/dev/null
assert grep -q $'org.gnome.desktop.interface\tcolor-scheme\tprefer-dark' "${STATE_DB}"
assert grep -q "hellskitchen-dark.css" "${FAKE_HOME}/.config/gtk-4.0/gtk.css"
"${FAKE_HOME}/.local/bin/hk-theme" status | grep -q "Mode.*: dark"
assert test $? -eq 0

# 6. Scoped rollback removes managed v2 files & preserves unrelated user files
bash "${SCRIPT_DIR}/rollback.sh" --scoped >/dev/null
assert test ! -e "${FAKE_HOME}/.local/bin/hk-mode"
assert test ! -e "${FAKE_HOME}/.config/gtk-4.0/gtk.css"
assert test ! -e "${FAKE_HOME}/.local/share/themes/HellsKitchen-Glass-Dark/gnome-shell/gnome-shell.css"
assert grep -q "original-user-gtk3" "${FAKE_HOME}/.config/gtk-3.0/bookmarks"

# 7. Unmanaged user gtk.css is NEVER overwritten
echo "/* my custom css */" > "${FAKE_HOME}/.config/gtk-4.0/gtk.css"
bash "${SCRIPT_DIR}/install.sh" --apply --component gtk >/dev/null
bash "${SCRIPT_DIR}/install.sh" --apply --component bin >/dev/null
"${FAKE_HOME}/.local/bin/hk-theme" dark >/dev/null 2>&1 || true
assert grep -q "my custom css" "${FAKE_HOME}/.config/gtk-4.0/gtk.css"

echo ""
echo "ISOLATED TEST SUMMARY: PASS=${PASS} FAIL=${FAIL}"
[[ "${FAIL}" -eq 0 ]]
