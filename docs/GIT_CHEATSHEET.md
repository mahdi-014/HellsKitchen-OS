# Git & Zsh Shortcut Cheat Sheet — HellsKitchen OS

## Git Aliases *(Configured by `12-git-configure.sh`)*

| Git Alias | Equivalent | Purpose |
| :--- | :--- | :--- |
| `git st` | `git status -sb` | Concise status + branch |
| `git br` | `git branch` | List/manage branches |
| `git co <branch>` | `git checkout <branch>` | Classic checkout |
| `git sw <branch>` | `git switch <branch>` | Modern branch switch |
| `git lg` | `git log --oneline --decorate --graph -n 20` | Clean commit graph |
| `git last` | `git log -1 HEAD --stat` | Latest commit + changed files |
| `git unstage <file>` | `git restore --staged -- <file>` | Move staged file back to unstaged |

## Existing Zsh Aliases *(Preserved From Phase 11)*

| Zsh Alias | Command |
| :--- | :--- |
| `gs` | `git status -sb` |
| `ga` | `git add` |
| `gcmt` | `git commit` |
| `gp` | `git push` |
| `glg` | `git log --oneline --decorate --graph -n 20` |

## Safe Everyday Workflow

```bash
git sw -c feat/my-change      # Create & switch to a feature branch
git st                        # Check modified/untracked files
git diff                      # Review every changed line (AI safety!)
git add path/to/file          # Stage intentional changes only
git commit -m "feat: summary" # Clear conventional commit
git lg                        # Inspect history graph
git push -u origin HEAD       # Push branch explicitly when ready
```
