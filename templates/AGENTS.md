# AGENTS.md — AI-Assisted Development Guidelines

Copy this file into the root of any new software project to guide **Antigravity** and other AI coding agents cleanly and safely.

---

## Core Engineering Rules
1. **Read before editing:** Inspect existing files, project layout, conventions, and tests before making changes.
2. **Preserve user modifications:** Do not overwrite, revert, or reformat unrelated user code.
3. **Minimal, focused diffs:** Solve the requested task cleanly without speculative refactoring or unrequested features.
4. **Use project-local environments:**
   - Python: local `.venv/` or `uv` — **never** `sudo pip install` or `--break-system-packages`.
   - Node.js: project-local `package.json` + `node_modules/` — **never** `sudo npm install -g`.
   - C/C++: keep compiler flags inside `Makefile` / `CMakeLists.txt`.
5. **Avoid unnecessary dependencies:** Prefer standard library solutions before adding external packages; ask before introducing heavy dependencies.
6. **Follow repository conventions:** Match naming, formatting, error handling, and typing already used in the project.

## Verification & Safety
7. **Always run relevant tests/builds** after changes and report exact results honestly. Never claim a command succeeded without verifying output.
8. **Protect credentials & secrets:** Never read, print, hardcode, or commit API keys, tokens, passwords, private keys, or `.env` files (keep `.env.example` with placeholders only).
9. **Never run destructive commands or auto-push:** Never run `git push`, force-push, `git reset --hard`, or delete user data without explicit user approval.
10. **Review before commit:** Summarize changed files and recommend reviewing `git diff` prior to committing.
11. **Document architecture decisions:** Keep `README.md` (and any decision notes) updated when commands, APIs, or structure change.
