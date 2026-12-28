#!/usr/bin/env bash
# HellsKitchen OS — Lightweight Project Scaffolder
# Usage:
#   new-project.sh <type> <project-name> [--category <name>] [--dest <dir>] [--with-agents] [--no-git]
# Types: c | cpp | cpp-cmake | cp | python | python-uv | javascript | typescript | node
set -euo pipefail

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
TPL_ROOT="${REPO_ROOT}/templates"

usage() {
  cat <<'EOF'
Usage:
  scripts/new-project.sh <type> <project-name> [options]

Types:
  c           C17 basic project (Makefile)
  cpp         C++20 basic project (Makefile)
  cpp-cmake   C++20 CMake + Ninja project
  cp          Competitive programming (C++20 + ASan/UBSan)
  python      Python stdlib + .venv project
  python-uv   Python pyproject.toml (uv-ready)
  javascript  JavaScript ESM project
  typescript  TypeScript local-tsc project
  node        Zero-dep Node.js HTTP backend

Options:
  --category <name>   Subfolder under ~/Development/ (Academic, Personal, Web, Python, AI, OpenSource, Practice, Playground)
  --dest <dir>        Explicit parent directory (overrides --category)
  --with-agents       Copy reusable AGENTS.md into project root
  --no-git            Skip optional git init prompt
  -h, --help          Show this help
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" || "$#" -lt 2 ]]; then
  usage
  [[ "$#" -lt 2 && "${1:-}" != "-h" && "${1:-}" != "--help" ]] && exit 1 || exit 0
fi

TYPE="$1"
NAME="$2"
shift 2

CATEGORY=""
DEST_OVERRIDE=""
WITH_AGENTS=0
NO_GIT=0

while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --category) CATEGORY="${2:-}"; shift 2 ;;
    --dest)     DEST_OVERRIDE="${2:-}"; shift 2 ;;
    --with-agents) WITH_AGENTS=1; shift ;;
    --no-git)   NO_GIT=1; shift ;;
    -h|--help)  usage; exit 0 ;;
    *) echo "ERROR: Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

# Strict project name validation (prevents path traversal & weird names).
if [[ ! "${NAME}" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || [[ "${NAME}" == *".."* ]]; then
  echo "ERROR: Invalid project name '${NAME}'. Use alphanumeric, '.', '_', '-' only (no '/', '..', leading '-')." >&2
  exit 1
fi

case "${TYPE}" in
  c)          TPL_DIR="${TPL_ROOT}/c-basic"; DEFAULT_CAT="Academic" ;;
  cpp)        TPL_DIR="${TPL_ROOT}/cpp-basic"; DEFAULT_CAT="Academic" ;;
  cpp-cmake)  TPL_DIR="${TPL_ROOT}/cpp-cmake"; DEFAULT_CAT="Personal" ;;
  cp)         TPL_DIR="${TPL_ROOT}/competitive-programming"; DEFAULT_CAT="Practice" ;;
  python)     TPL_DIR="${TPL_ROOT}/python-basic"; DEFAULT_CAT="Python" ;;
  python-uv)  TPL_DIR="${TPL_ROOT}/python-uv"; DEFAULT_CAT="Python" ;;
  javascript) TPL_DIR="${TPL_ROOT}/javascript-basic"; DEFAULT_CAT="Web" ;;
  typescript) TPL_DIR="${TPL_ROOT}/typescript-basic"; DEFAULT_CAT="Web" ;;
  node)       TPL_DIR="${TPL_ROOT}/node-backend"; DEFAULT_CAT="Web" ;;
  *) echo "ERROR: Unknown type '${TYPE}'." >&2; usage; exit 1 ;;
esac

if [[ ! -d "${TPL_DIR}" ]]; then
  echo "ERROR: Template directory missing: ${TPL_DIR}" >&2
  exit 1
fi

if [[ -n "${DEST_OVERRIDE}" ]]; then
  PARENT_DIR="${DEST_OVERRIDE}"
else
  CAT="${CATEGORY:-${DEFAULT_CAT}}"
  if [[ ! "${CAT}" =~ ^[A-Za-z0-9_-]+$ ]]; then
    echo "ERROR: Invalid category '${CAT}'." >&2
    exit 1
  fi
  PARENT_DIR="${HOME}/Development/${CAT}"
fi

TARGET="${PARENT_DIR}/${NAME}"

# Never overwrite existing directories.
if [[ -e "${TARGET}" ]]; then
  echo "ERROR: Target already exists — refusing to overwrite: ${TARGET}" >&2
  exit 1
fi

mkdir -p "${PARENT_DIR}"
cp -r "${TPL_DIR}" "${TARGET}"

if [[ "${WITH_AGENTS}" -eq 1 && -f "${TPL_ROOT}/AGENTS.md" ]]; then
  cp "${TPL_ROOT}/AGENTS.md" "${TARGET}/AGENTS.md"
fi

echo "Created '${TYPE}' project at: ${TARGET}"

# Ask before initializing Git (never auto-commit or auto-push).
if [[ "${NO_GIT}" -eq 0 && -t 0 ]] && command -v git >/dev/null 2>&1; then
  read -r -p "Initialize an empty Git repository here ('git init' only)? [y/N]: " ans
  if [[ "${ans}" == "y" || "${ans}" == "Y" ]]; then
    git -C "${TARGET}" init -q
    echo "Initialized empty Git repo (branch: $(git -C "${TARGET}" branch --show-current)). No commits made."
  fi
fi

echo "Next steps: cd '${TARGET}' && cat README.md"
