# Phase 12 Implementation — Professional Git & GitHub Setup

**Date:** 2026-12-26 (+06:00)  
**Prerequisite Recorded:** Phase 11 passed (**`PASS: 22 / FAIL: 0 / WARN: 0`**, Zsh `5.9` `69.1 ms`, Bash `28.2 ms` preserved as `$SHELL`, Starship `1.22.1`).

> [!IMPORTANT]
> **Honest Execution Boundary:** Zero packages installed, zero live `~/.gitconfig` edits, zero SSH keys generated, zero GitHub authentication attempted, and zero credentials exposed inside the sandbox. All backups store privately under `~/.local/state/hellskitchen-git-backup/` (`chmod 700/600`) — **never inside the project workspace**.

---

## 1. Credential-Safe Audit Findings

| Item | Verified Status |
| :--- | :--- |
| **`git`** | `git version 2.53.0` (installed) |
| **`gh` (GitHub CLI)** | Not installed — official candidate **`2.46.0-4`** (`Ubuntu:26.04/resolute`, `0` removals) |
| **OpenSSH Client** | `OpenSSH_10.2p1` (installed; `~/.ssh` exists — contents **not** inspected) |
| **`SSH_AUTH_SOCK`** | Unset in sandbox |
| **`user.name` / `user.email`** | Status checked only (boolean; values never printed) |
| **`init.defaultBranch` / `core.excludesfile` / `credential.helper`** | Checked cleanly in sandbox (unset inside sandbox home) |
| **Existing Aliases** | None inside sandbox |

---

## 2. Deliverables Created

### Scripts (`scripts/`)
- [12-git-install.sh](file:///home/mahdi/Ubuntu-Setup/scripts/12-git-install.sh) — Installs official `gh 2.46.0-4` with simulation check + interactive `[y/N]` (no `-y`, no third-party repos).
- [12-git-configure.sh](file:///home/mahdi/Ubuntu-Setup/scripts/12-git-configure.sh) — Non-root; private backup (`700/600`), safe core settings (`main`, `color.ui=auto`, `fetch.prune=true`, `status.short`, `status.branch`), non-destructive aliases (`st`, `br`, `co`, `sw`, `lg`, `last`, `unstage`), global gitignore (`~/.config/git/ignore`, appends missing entries only), and 8 empty `~/Development/*` folders.
- [12-git-identity.sh](file:///home/mahdi/Ubuntu-Setup/scripts/12-git-identity.sh) — Interactive local identity setup supporting GitHub noreply emails (never echoes secrets or guesses values).
- [12-git-verify.sh](file:///home/mahdi/Ubuntu-Setup/scripts/12-git-verify.sh) — Credential-safe verification + **isolated `/tmp` local test repo** (zero network calls).
- [12-git-rollback.sh](file:///home/mahdi/Ubuntu-Setup/scripts/12-git-rollback.sh) — Targeted rollback of managed Git keys only (preserves `~/Development/*`, SSH keys, identity & packages).

### Ignore Templates (`configs/git/`)
- [gitignore_global](file:///home/mahdi/Ubuntu-Setup/configs/git/gitignore_global)
- [python.gitignore](file:///home/mahdi/Ubuntu-Setup/configs/git/templates/python.gitignore)
- [node.gitignore](file:///home/mahdi/Ubuntu-Setup/configs/git/templates/node.gitignore)
- [c_cpp.gitignore](file:///home/mahdi/Ubuntu-Setup/configs/git/templates/c_cpp.gitignore)
- [general.gitignore](file:///home/mahdi/Ubuntu-Setup/configs/git/templates/general.gitignore)

### Guides (`docs/`)
- [GIT_GUIDE.md](file:///home/mahdi/Ubuntu-Setup/docs/GIT_GUIDE.md)
- [GITHUB_AUTHENTICATION.md](file:///home/mahdi/Ubuntu-Setup/docs/GITHUB_AUTHENTICATION.md)
- [GIT_CHEATSHEET.md](file:///home/mahdi/Ubuntu-Setup/docs/GIT_CHEATSHEET.md)
- [AI_GIT_SAFETY.md](file:///home/mahdi/Ubuntu-Setup/docs/AI_GIT_SAFETY.md)

---

## 3. Sandbox Verification Completed
- `bash -n`: **0 syntax errors** on all 5 scripts.
- `12-git-install.sh --dry-run`: **`0 upgraded, 1 newly installed, 0 to remove`** (`gh 2.46.0-4`).
- `12-git-configure.sh --dry-run`: clean preview, leaves `user.name`, `user.email`, `credential.helper`, `pull`/`merge`/`rebase`, and SSH keys untouched.
- **Isolated temp-repo template test:** **`ALL_4_GITIGNORE_TEMPLATES_PASS`** (confirmed `.env`, venvs, `node_modules`, build artifacts ignored and `.env.example` + source files kept!).

---

## 4. Exact Host Terminal Commands *(Run Sequentially)*

```bash
# 1. Install GitHub CLI (interactive sudo, official Ubuntu repo)
/home/mahdi/Ubuntu-Setup/scripts/12-git-install.sh

# 2. Apply safe Git config, aliases, global ignore & ~/Development/* (NO sudo!)
/home/mahdi/Ubuntu-Setup/scripts/12-git-configure.sh

# 3. Configure Git identity interactively (use GitHub noreply if preferred)
/home/mahdi/Ubuntu-Setup/scripts/12-git-identity.sh

# 4. Verify everything (credential-safe + isolated /tmp repo test, zero network)
/home/mahdi/Ubuntu-Setup/scripts/12-git-verify.sh
```

**Rollback (anytime):**
```bash
/home/mahdi/Ubuntu-Setup/scripts/12-git-rollback.sh
```

*(Stopped cleanly before GitHub authentication and programming language installation — run manual auth via `docs/GITHUB_AUTHENTICATION.md` only when ready!)*


---

## 5. Verification Script Fix (`2026-12-26`)

- **Symptom Reported on Host:** `PASS=32 FAIL=0 WARN=0`, yet isolated temp-repo test printed `fatal: could not resolve 'HEAD'`.
- **Root Cause (2 Bugs in `scripts/12-git-verify.sh`):**
  1. **Exact failing command:** `git unstage app.txt` (`git restore --staged -- app.txt`) ran *before* any commit existed, so `HEAD` could not be resolved (`exit 128`).
  2. **Masked exit status:** The temp-repo subshell `( ... )` lacked `set -e`, so it continued past `exit 128` to `git commit`/`git st`/`git lg`/`git last` and exited `0` (reporting `[PASS]`).
- **Fix Applied:**
  - Set `user.name` / `user.email` locally inside `${TMP_REPO}` only (`git config --local`).
  - Create an initial commit (`base.txt` + `.env.example`) **before** testing `git unstage` and `git last`.
  - Stage `app.txt` with known content, confirm it is in `git diff --cached --name-only`, run `git unstage app.txt`, check its exact exit status, confirm it is removed from the staged index, and confirm its working-tree content is unchanged.
  - Check `git st`, `git lg`, and `git last` individually for exit status `0` and non-empty output without hiding stderr.
- **Sandbox Test (`HOME=/tmp/hk-fakehome-*`, zero global changes):** All **13/13** isolated temp-repo checks passed with zero `fatal:` errors (`PASS=41 FAIL=0 WARN=3`; `gh version 2.46.0` detected).
- **Rerun Locally:**
  ```bash
  /home/mahdi/Ubuntu-Setup/scripts/12-git-verify.sh
  ```
