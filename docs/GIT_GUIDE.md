# Professional Git Guide — HellsKitchen OS

## 1. Core Design Decisions & Why `pull` / `merge` / `rebase` Were Left Default

| Setting | Value | Rationale |
| :--- | :--- | :--- |
| `init.defaultBranch` | `main` | Modern GitHub & industry default |
| `color.ui` | `auto` | Readable diffs/status in Ptyxis, plain text when piped |
| `fetch.prune` | `true` | Automatically drops stale remote-tracking refs deleted on GitHub |
| `status.short` + `status.branch` | `true` | Concise `branch` + `M`/`??`/`A` status by default |
| `core.excludesfile` | `~/.config/git/ignore` | Ignores OS/editor junk globally without polluting project `.gitignore` |
| `pull.rebase` / `merge.ff` | **Left default** | Avoids surprising merge-vs-rebase behavior on shared coursework repos! |

### Understanding `pull` / `merge` / `rebase` (Before Ever Changing)
- **Merge (`git pull` with `pull.rebase=false`):** Preserves true chronological history with merge commits; safest for beginners & team branches.
- **Rebase (`pull.rebase=true`):** Produces a linear history by replaying your local commits on top of upstream — cleaner log, **but** can feel confusing on conflicts and must **never** be force-pushed to shared branches.
- **Fast-forward only (`pull.ff=only`):** Safest explicit mode — refuses implicit merge/rebase so you consciously choose how to integrate diverged branches.

---

## 2. Project Directory Layout (`~/Development/`)

```text
~/Development/
├── Academic/     # University coursework, labs, assignments
├── Personal/     # Personal software projects
├── Web/          # JS/TS, React, Next.js, web apps
├── Python/       # Scripts, APIs, automation, data projects
├── AI/           # AI-assisted apps, prompts, tooling experiments
├── OpenSource/   # Forks & upstream contributions
├── Practice/     # DSA, competitive programming, problem solving
└── Playground/   # Throwaway prototypes & quick tests
```

---

## 3. Using Project `.gitignore` Templates

When starting a new repo, copy the matching template into the project root:
```bash
cp /home/mahdi/Ubuntu-Setup/configs/git/templates/python.gitignore .gitignore
# or: node.gitignore | c_cpp.gitignore | general.gitignore
```

> [!WARNING]
> **`.gitignore` does NOT protect files that were already committed!**  
> If a secret (e.g., `.env`) was accidentally tracked before adding it to `.gitignore`, untrack it (`git rm --cached .env`) **and immediately rotate/revoke the leaked key** — removing it in a new commit does *not* erase it from Git history.
