#!/usr/bin/env bash
# HellsKitchen OS — Zero-Clutter LaTeX Configuration Installer (Non-Root)
# Installs ~/.config/latexmk/latexmkrc so EVERY LaTeX project folder contains ONLY
# your .tex/.bib source files and the single final .pdf (NO .aux/.log/.bbl/.fls/.fdb_latexmk/.synctex.gz!).
#
# Also works cleanly when TeXstudio, Antigravity IDE, or Terminal runs `latexmk`!
# Usage:
#   ./scripts/22-latex-clean-setup.sh [--dry-run]   # read-only preview (default)
#   ./scripts/22-latex-clean-setup.sh --apply       # install ~/.config/latexmk/latexmkrc (backs up existing)
#   ./scripts/22-latex-clean-setup.sh --verify      # compile a test .tex + .bib in /tmp & verify clean folder
#   ./scripts/22-latex-clean-setup.sh --rollback    # restore previous latexmkrc (or remove managed one)
set -euo pipefail

MODE="dry-run"
case "${1:-}" in
  --apply)    MODE="apply" ;;
  --verify)   MODE="verify" ;;
  --rollback) MODE="rollback" ;;
  --dry-run|"") MODE="dry-run" ;;
  -h|--help)  sed -n '2,11p' "$0"; exit 0 ;;
  *) echo "Unknown option: $1" >&2; exit 1 ;;
esac

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SRC="${REPO_ROOT}/configs/latex/latexmkrc"
DEST_DIR="${HOME}/.config/latexmk"
DEST="${DEST_DIR}/latexmkrc"
BACKUP_ROOT="${HELLSKITCHEN_BACKUP_ROOT:-${REPO_ROOT}/backups}"
PTR="${BACKUP_ROOT}/phase22-latexmkrc-latest.path"
STAMP="$(date +%Y%m%d-%H%M%S)"

case "${MODE}" in
  dry-run)
    echo "[DRY-RUN] Zero changes made."
    echo "  Source : ${SRC}"
    echo "  Target : ${DEST}"
    echo "  Result : ALL aux/log/bbl/blg/fls/fdb_latexmk go to /tmp/latex-aux-\$UID/<hash>/"
    echo "           NO .synctex.gz created (-synctex=0)"
    echo "           ONLY .tex/.bib + final .pdf stay in each project folder!"
    echo ""
    echo "Note: For TeXstudio, set Default Compiler -> Latexmk (Options -> Configure TeXstudio -> Build)."
    echo "      (Also works with Antigravity IDE / VS Code LaTeX Workshop & terminal 'latexmk main.tex'.)"
    ;;

  apply)
    [[ -f "${SRC}" ]] || { echo "ERROR: Missing source config ${SRC}" >&2; exit 1; }
    mkdir -p "${DEST_DIR}"
    if [[ ! -f "${PTR}" ]]; then
      BDIR="${BACKUP_ROOT}/phase22-latex-${STAMP}"
      mkdir -p "${BDIR}"
      if [[ -f "${DEST}" ]]; then
        cp -p "${DEST}" "${BDIR}/latexmkrc.orig"
        echo "FILE" > "${BDIR}/state"
      else
        echo "ABSENT" > "${BDIR}/state"
      fi
      echo "${BDIR}" > "${PTR}"
      echo "Backup recorded: ${BDIR}"
    fi
    cp "${SRC}" "${DEST}"
    chmod 644 "${DEST}"
    echo "[APPLIED] Installed ${DEST}"
    echo "Next: $0 --verify"
    ;;

  verify)
    echo "=== Verifying Zero-Clutter LaTeX Build ==="
    [[ -f "${DEST}" ]] || { echo "[FAIL] Missing ${DEST}"; exit 1; }
    command -v latexmk >/dev/null 2>&1 || { echo "[FAIL] latexmk missing"; exit 1; }
    T="$(mktemp -d)"
    trap 'rm -rf "${T}"' EXIT
    P="${T}/proj"
    mkdir -p "${P}"
    cat > "${P}/references.bib" <<'EOF'
@article{test2026,
  author = {Mahdi},
  title  = {Zero Clutter Verification},
  year   = {2026}
}
EOF
    cat > "${P}/main.tex" <<'EOF'
\documentclass{article}
\begin{document}
Hello \LaTeX! Ref~\cite{test2026}.
\bibliographystyle{plain}
\bibliography{references}
\end{document}
EOF
    (cd "${P}" && latexmk main.tex >/dev/null 2>&1)
    echo "Files inside test project folder:"
    ls -1A "${P}" | sed 's/^/  /'
    FILES="$(ls -1A "${P}" | sort | tr '\n' ' ')"
    if [[ "${FILES}" == "main.pdf main.tex references.bib " ]]; then
      echo "[PASS] EXACTLY 3 files (main.tex, references.bib, main.pdf) — ZERO extra or hidden files!"
    else
      echo "[FAIL] Unexpected files in project folder: ${FILES}"
      exit 1
    fi
    ;;

  rollback)
    if [[ ! -f "${PTR}" ]]; then
      echo "[INFO] No Phase 22 latexmk backup pointer found."
      exit 0
    fi
    BDIR="$(cat "${PTR}")"
    ST="$(cat "${BDIR}/state" 2>/dev/null || echo 'ABSENT')"
    if [[ "${ST}" == "FILE" && -f "${BDIR}/latexmkrc.orig" ]]; then
      cp -p "${BDIR}/latexmkrc.orig" "${DEST}"
      echo "[RESTORED] ${DEST}"
    elif [[ -f "${DEST}" ]]; then
      rm -f "${DEST}"
      echo "[REMOVED] ${DEST}"
    fi
    rm -f "${PTR}"
    echo "Rollback complete."
    ;;
esac
