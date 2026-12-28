#!/usr/bin/env bash
# HellsKitchen OS — Phase 12 Read-Only Verification & Isolated Temp-Repo Test
# Credential-safe: NEVER prints emails, tokens, private keys, or full git config.
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Tooling Availability ==="
command -v git >/dev/null 2>&1 && ok "git available: $(git --version)" || bad "git missing"
command -v gh >/dev/null 2>&1 && ok "gh available: $(gh --version | head -n 1)" || warn "gh not installed yet (run 12-git-install.sh)"
command -v ssh >/dev/null 2>&1 && ok "OpenSSH client available" || warn "ssh missing"
[[ -n "${SSH_AUTH_SOCK:-}" ]] && ok "SSH_AUTH_SOCK is set" || warn "SSH_AUTH_SOCK unset (normal until SSH agent started)"

echo ""
echo "=== 2. Credential-Safe Global Git Config Status ==="
git config --global --get user.name >/dev/null 2>&1 && ok "user.name: configured" || warn "user.name: unset (run 12-git-identity.sh)"
git config --global --get user.email >/dev/null 2>&1 && ok "user.email: configured" || warn "user.email: unset (run 12-git-identity.sh)"
[[ "$(git config --global --get init.defaultBranch 2>/dev/null)" == "main" ]] && ok "init.defaultBranch = main" || bad "init.defaultBranch != main"
[[ "$(git config --global --get color.ui 2>/dev/null)" == "auto" ]] && ok "color.ui = auto" || bad "color.ui != auto"
[[ "$(git config --global --get fetch.prune 2>/dev/null)" == "true" ]] && ok "fetch.prune = true" || bad "fetch.prune != true"

for alias_name in st br co sw lg last unstage; do
  git config --global --get "alias.${alias_name}" >/dev/null 2>&1 && ok "alias.${alias_name} configured" || bad "alias.${alias_name} missing"
done

EXCL="$(git config --global --get core.excludesfile 2>/dev/null || true)"
if [[ -n "${EXCL}" && -f "${EXCL/#\~/$HOME}" ]]; then
  ok "Global gitignore present: ${EXCL}"
  for entry in ".DS_Store" "Thumbs.db" "*.swp" "*.swo" "*~"; do
    grep -qxF "${entry}" "${EXCL/#\~/$HOME}" && ok "  ignore has '${entry}'" || bad "  ignore missing '${entry}'"
  done
else
  bad "core.excludesfile unset or file missing"
fi

echo ""
echo "=== 3. Project Directories (~/Development/*) ==="
for d in Academic Personal Web Python AI OpenSource Practice Playground; do
  [[ -d "${HOME}/Development/${d}" ]] && ok "~/Development/${d}" || bad "Missing ~/Development/${d}"
done

echo ""
echo "=== 4. Isolated Local Temp Repository Test (Zero Network) ==="
TMP_REPO="$(mktemp -d /tmp/hk-git-test-XXXXXX)"
trap 'rm -rf "${TMP_REPO}"' EXIT

(
  cd "${TMP_REPO}" || exit 1
  if ! git init -q; then
    echo "  ERROR: git init failed" >&2
    exit 1
  fi
) && ok "temp repo: git init succeeded" || bad "temp repo: git init failed"

# Use strictly LOCAL identity inside the temp repo (never modifies global config).
git -C "${TMP_REPO}" config --local user.name "Local Test" \
  && git -C "${TMP_REPO}" config --local user.email "test@example.invalid" \
  && ok "temp repo: local test identity configured" \
  || bad "temp repo: failed to set local test identity"

BRANCH="$(git -C "${TMP_REPO}" branch --show-current)"
[[ "${BRANCH}" == "main" ]] \
  && ok "temp repo: default branch is 'main'" \
  || bad "temp repo: default branch is '${BRANCH}' (expected 'main')"

printf 'base\n' > "${TMP_REPO}/base.txt"
printf 'EXAMPLE=1\n' > "${TMP_REPO}/.env.example"
printf 'junk\n' > "${TMP_REPO}/.DS_Store"

git -C "${TMP_REPO}" check-ignore -q .DS_Store \
  && ok "temp repo: .DS_Store ignored by global gitignore" \
  || bad "temp repo: .DS_Store was NOT ignored"

if git -C "${TMP_REPO}" check-ignore -q .env.example; then
  bad "temp repo: .env.example was wrongly ignored"
else
  rc=$?
  [[ "${rc}" -eq 1 ]] \
    && ok "temp repo: .env.example NOT ignored" \
    || bad "temp repo: git check-ignore returned unexpected code ${rc}"
fi

# Create initial commit so HEAD exists BEFORE testing HEAD-dependent operations (git unstage, git last).
if git -C "${TMP_REPO}" add base.txt .env.example \
   && git -C "${TMP_REPO}" commit -q -m "chore: initial test commit"; then
  ok "temp repo: initial commit created (HEAD valid)"
else
  bad "temp repo: failed to create initial commit"
fi

# Verify git unstage actually unstages app.txt AND preserves its working-tree content.
TEST_CONTENT="hellskitchen-working-tree-test"
printf '%s\n' "${TEST_CONTENT}" > "${TMP_REPO}/app.txt"

if git -C "${TMP_REPO}" add app.txt; then
  if git -C "${TMP_REPO}" diff --cached --name-only | grep -qx 'app.txt'; then
    ok "temp repo: app.txt staged before unstage test"
  else
    bad "temp repo: app.txt not found in staged index"
  fi
else
  bad "temp repo: git add app.txt failed"
fi

if git -C "${TMP_REPO}" unstage app.txt; then
  ok "temp repo: 'git unstage app.txt' exited 0"
  if git -C "${TMP_REPO}" diff --cached --name-only | grep -qx 'app.txt'; then
    bad "temp repo: app.txt is still staged after 'git unstage'"
  else
    ok "temp repo: app.txt removed from staged index"
  fi
  ACTUAL_CONTENT="$(cat "${TMP_REPO}/app.txt" 2>/dev/null || echo '')"
  if [[ "${ACTUAL_CONTENT}" == "${TEST_CONTENT}" ]]; then
    ok "temp repo: app.txt working-tree contents preserved"
  else
    bad "temp repo: app.txt working-tree content altered (got '${ACTUAL_CONTENT}')"
  fi
else
  bad "temp repo: 'git unstage app.txt' failed"
fi

# Check each alias command's individual exit status and non-empty output (stderr NOT hidden).
for cmd_alias in st lg last; do
  if OUT="$(git -C "${TMP_REPO}" "${cmd_alias}")" && [[ -n "${OUT}" ]]; then
    ok "temp repo: 'git ${cmd_alias}' exited 0 with output"
  else
    bad "temp repo: 'git ${cmd_alias}' failed or returned empty output"
  fi
done

echo ""
echo "=== 5. Backup Permissions Check ==="
BACKUP_ROOT="${HOME}/.local/state/hellskitchen-git-backup"
if [[ -d "${BACKUP_ROOT}" ]]; then
  PERM="$(stat -c '%a' "${BACKUP_ROOT}")"
  [[ "${PERM}" == "700" ]] && ok "Private backup dir mode 700" || warn "Backup dir mode is ${PERM} (expected 700)"
fi

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
