#!/usr/bin/env bash
# HellsKitchen OS — Phase 12B: Safe User-Level Git Config, Aliases, Global Ignore & Folders
# Stores backups privately at ~/.local/state/hellskitchen-git-backup (mode 700/600),
# NEVER inside the project workspace. NEVER prints credentials/emails/full config.
# NEVER modifies pull/rebase/merge, user identity, credentials, or existing repos.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Previewing Phase 12B (Git Configuration) — no files or settings written."
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git is not installed." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
GLOBAL_IGNORE_SRC="${REPO_ROOT}/configs/git/gitignore_global"
BACKUP_ROOT="${HOME}/.local/state/hellskitchen-git-backup"
LATEST_PTR="${BACKUP_ROOT}/latest.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/run-${STAMP}"
STATE_FILE="${BACKUP_DIR}/managed-keys.tsv"

SAVE_STATE=1
if [[ -f "${LATEST_PTR}" && -f "$(cat "${LATEST_PTR}")/managed-keys.tsv" ]]; then
  SAVE_STATE=0
  echo "INFO: Existing private Git rollback state preserved (path not printed with contents)."
fi

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  umask 077
  mkdir -p "${BACKUP_DIR}"
  chmod 700 "${BACKUP_ROOT}" "${BACKUP_DIR}"
  if [[ -f "${HOME}/.gitconfig" ]]; then
    cp -p "${HOME}/.gitconfig" "${BACKUP_DIR}/gitconfig.orig"
    chmod 600 "${BACKUP_DIR}/gitconfig.orig"
  fi
  echo "# Format: KEY<TAB>MODE(EXPLICIT|UNSET)<TAB>ORIGINAL_VALUE" > "${STATE_FILE}"
  chmod 600 "${STATE_FILE}"
fi

record_key() {
  local key="$1"
  if [[ "${DRY_RUN}" -eq 1 || "${SAVE_STATE}" -eq 0 ]]; then
    return 0
  fi
  if grep -qP "^\Q${key}\E\t" "${STATE_FILE}" 2>/dev/null; then
    return 0
  fi
  if git config --global --get "${key}" >/dev/null 2>&1; then
    local val
    val="$(git config --global --get "${key}")"
    printf '%s\tEXPLICIT\t%s\n' "${key}" "${val}" >> "${STATE_FILE}"
  else
    printf '%s\tUNSET\t\n' "${key}" >> "${STATE_FILE}"
  fi
}

apply_git_key() {
  local key="$1" value="$2" label="$3" preserve_if_set="${4:-0}"
  local current=""
  if git config --global --get "${key}" >/dev/null 2>&1; then
    current="$(git config --global --get "${key}")"
    if [[ "${current}" == "${value}" ]]; then
      echo "OK (already set): ${label} (${key})"
      return 0
    fi
    if [[ "${preserve_if_set}" -eq 1 ]]; then
      echo "SKIP (preserving existing user value): ${label} (${key})"
      return 0
    fi
  fi
  record_key "${key}"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] SET: ${label} (${key}) = ${value}"
  else
    git config --global "${key}" "${value}"
    echo "APPLIED: ${label} (${key}) = ${value}"
  fi
}

echo "=== STEP 1: Safe Core Git Settings (pull/rebase/merge/identity untouched) ==="
apply_git_key "init.defaultBranch" "main" "Default branch" 0
apply_git_key "color.ui" "auto" "Auto terminal colors" 0
apply_git_key "fetch.prune" "true" "Prune deleted remote branches on fetch" 0
apply_git_key "status.short" "true" "Helpful concise status" 0
apply_git_key "status.branch" "true" "Show branch in concise status" 0

echo ""
echo "=== STEP 2: Non-Destructive Git Aliases (preserving existing aliases) ==="
apply_git_key "alias.st" "status -sb" "alias.st" 1
apply_git_key "alias.br" "branch" "alias.br" 1
apply_git_key "alias.co" "checkout" "alias.co" 1
apply_git_key "alias.sw" "switch" "alias.sw" 1
apply_git_key "alias.lg" "log --oneline --decorate --graph -n 20" "alias.lg" 1
apply_git_key "alias.last" "log -1 HEAD --stat" "alias.last" 1
apply_git_key "alias.unstage" "restore --staged --" "alias.unstage" 1

echo ""
echo "=== STEP 3: Global Gitignore (preserve existing entries) ==="
EXISTING_EXCLUDES="$(git config --global --get core.excludesfile 2>/dev/null || true)"
if [[ -n "${EXISTING_EXCLUDES}" ]]; then
  IGNORE_TARGET="${EXISTING_EXCLUDES/#\~/$HOME}"
  echo "INFO: Preserving existing core.excludesfile path: ${EXISTING_EXCLUDES}"
else
  IGNORE_TARGET="${HOME}/.config/git/ignore"
  apply_git_key "core.excludesfile" "${IGNORE_TARGET}" "Global gitignore path" 0
fi

ENTRIES=(".DS_Store" "Thumbs.db" "*.swp" "*.swo" "*~")
if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] ENSURE entries present in ${IGNORE_TARGET}: ${ENTRIES[*]}"
else
  mkdir -p "$(dirname "${IGNORE_TARGET}")"
  if [[ -f "${IGNORE_TARGET}" && "${SAVE_STATE}" -eq 1 ]]; then
    cp -p "${IGNORE_TARGET}" "${BACKUP_DIR}/gitignore.orig"
    chmod 600 "${BACKUP_DIR}/gitignore.orig"
  fi
  if [[ ! -f "${IGNORE_TARGET}" ]]; then
    cp "${GLOBAL_IGNORE_SRC}" "${IGNORE_TARGET}"
    echo "APPLIED: Created ${IGNORE_TARGET} from template"
  else
    for entry in "${ENTRIES[@]}"; do
      if ! grep -qxF "${entry}" "${IGNORE_TARGET}"; then
        echo "${entry}" >> "${IGNORE_TARGET}"
        echo "APPENDED to ${IGNORE_TARGET}: ${entry}"
      fi
    done
  fi
fi

echo ""
echo "=== STEP 4: Project Directory Organization (~/Development/*) ==="
DEV_DIRS=(
  Academic
  Personal
  Web
  Python
  AI
  OpenSource
  Practice
  Playground
)
for d in "${DEV_DIRS[@]}"; do
  target="${HOME}/Development/${d}"
  if [[ -d "${target}" ]]; then
    echo "OK (exists): ${target}"
  elif [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] MKDIR: ${target}"
  else
    mkdir -p "${target}"
    echo "CREATED: ${target}"
  fi
done

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_STATE}" -eq 1 ]]; then
  echo "${BACKUP_DIR}" > "${LATEST_PTR}"
  chmod 600 "${LATEST_PTR}"
  echo "Private rollback state saved (mode 700/600)."
fi

echo ""
echo "Untouched: user.name, user.email, credential.helper, pull/merge/rebase, SSH keys, existing repos."
echo "Next steps:"
echo "  1) Optional identity setup : /home/mahdi/Ubuntu-Setup/scripts/12-git-identity.sh"
echo "  2) Verification            : /home/mahdi/Ubuntu-Setup/scripts/12-git-verify.sh"
