#!/usr/bin/env bash
# HellsKitchen OS — Phase 19A.3 Read-Only Rendering & Compositor Error Diagnostics
# Captures fresh journal counts for the exact GNOME Shell 50 errors observed on host.
# Usage:
#   ./19-rendering-diagnostics.sh                      # current boot summary
#   ./19-rendering-diagnostics.sh --since "2026-12-27 02:45:00"
# Zero sudo. Zero settings changes. Zero extensions touched.
set -uo pipefail

SINCE_ARG=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --since) SINCE_ARG="${2:-}"; shift 2 ;;
    -h|--help) sed -n '2,7p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
LOG_DIR="${REPO_ROOT}/logs"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="${LOG_DIR}/phase19a3-rendering-${STAMP}.txt"
mkdir -p "${LOG_DIR}"

JC_ARGS=(--user --no-pager)
if [[ -n "${SINCE_ARG}" ]]; then
  JC_ARGS+=(--since "${SINCE_ARG}")
  SCOPE="since ${SINCE_ARG}"
else
  JC_ARGS+=(-b)
  SCOPE="current boot"
fi

{
  echo "============================================================"
  echo "HellsKitchen OS — Rendering Diagnostics (${STAMP})"
  echo "Scope: ${SCOPE}"
  echo "============================================================"

  RAW_LOG="$(journalctl "${JC_ARGS[@]}" -p warning..emerg 2>/dev/null || true)"

  count_re() {
    local label="$1" pat="$2" cnt
    cnt="$(printf '%s\n' "${RAW_LOG}" | grep -ciE "${pat}" || true)"
    printf "  %-48s : %s\n" "${label}" "${cnt}"
  }

  echo ""
  echo "=== Error Pattern Counts ==="
  count_re "stage views / needs an allocation"         "needs an allocation|stage views"
  count_re "Error in size change accounting"           "size change accounting"
  count_re "scale-x / scale-y value 'inf'"             "scale-[xy].*inf|inf.*scale-[xy]"
  count_re "JS Error / TypeError / ReferenceError"     "JS ERROR|TypeError|ReferenceError"
  count_re "Blur my Shell messages"                    "blur-my-shell"
  count_re "Tiling Assistant messages"                 "tiling-assistant"
  count_re "Ubuntu Dock / dash-to-dock messages"       "dash-to-dock|ubuntu-dock"
  count_re "GTK / CSS parser warnings"                 "gtk.*warning|css.*error|Theme parsing"

  echo ""
  echo "=== Active Animation & Rendering State ==="
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    echo "  enable-animations          : $(gsettings get org.gnome.desktop.interface enable-animations 2>/dev/null || echo 'N/A')"
    echo "  tile-animations            : $(gsettings get org.gnome.shell.extensions.tiling-assistant enable-tile-animations 2>/dev/null || echo 'N/A')"
    echo "  untile-animations          : $(gsettings get org.gnome.shell.extensions.tiling-assistant enable-untile-animations 2>/dev/null || echo 'N/A')"
    echo "  show-windows-preview       : $(gsettings get org.gnome.shell.extensions.dash-to-dock show-windows-preview 2>/dev/null || echo 'N/A')"
    echo "  click-action               : $(gsettings get org.gnome.shell.extensions.dash-to-dock click-action 2>/dev/null || echo 'N/A')"
    echo "  blur-my-shell enabled?     : $(gnome-extensions list --enabled 2>/dev/null | grep -qx 'blur-my-shell@aunetx' && echo 'yes' || echo 'no')"
    echo "  tiling-assistant enabled?  : $(gnome-extensions list --enabled 2>/dev/null | grep -qx 'tiling-assistant@ubuntu.com' && echo 'yes' || echo 'no')"
    echo "  gnome-shell RSS (KB)       : $(ps -C gnome-shell -o rss= 2>/dev/null | xargs || echo 'N/A')"
  else
    echo "  [SKIP] DBUS_SESSION_BUS_ADDRESS unset."
  fi

  echo ""
  echo "=== Last 25 Matching Journal Lines ==="
  printf '%s\n' "${RAW_LOG}" | \
    grep -iE "needs an allocation|size change accounting|scale-[xy]|JS ERROR|blur-my-shell|tiling-assistant|dash-to-dock|Theme parsing" | \
    tail -n 25 || echo "  (none)"

  echo ""
  echo "Saved report: ${OUT}"
} | tee "${OUT}"
