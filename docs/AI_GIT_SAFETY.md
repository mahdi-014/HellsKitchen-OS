# AI-Assisted Development Git Safety Checklist

Use this checklist on every project where **Antigravity** or other cloud AI tools write, refactor, or debug code.

---

## Before Staging / Committing
- [ ] Run `git st` to spot unexpected new, untracked, or temporary files
- [ ] Run `git diff` (and `git diff --staged`) and **read every generated line**
- [ ] Confirm **no API keys, tokens, passwords, private keys, or `.env` files** are staged
- [ ] Confirm only `.env.example` (with dummy placeholder values) is committed
- [ ] Confirm existing user modifications were **not** accidentally overwritten or reverted
- [ ] Run tests/linters/builds to verify AI-generated code actually works

## Before Pushing or Publishing
- [ ] **Never** allow automatic `git push` or repository publication without explicit review
- [ ] Double-check repository visibility (**Private** vs **Public**) for coursework, client work, or prototypes
- [ ] Avoid force-push (`git push --force`), `git reset --hard`, or `git clean -fd` unless you understand exactly what will be lost
- [ ] Confirm commit email uses your intended address (e.g., GitHub noreply)

## If a Secret Is Accidentally Committed
1. **Immediately revoke / rotate** the exposed key in the provider dashboard (assume it is compromised).
2. Untrack the file (`git rm --cached <file>`) and add it to `.gitignore`.
3. If already pushed to a public repo, remove it from Git history or delete/recreate the repo after rotating credentials.
