# Developer Terminal Guide — HellsKitchen OS

> Powered by **`Ptyxis 50.1` + `Zsh` + `Starship` + `zoxide` + `fzf` + `ripgrep` + `bat` + `btop`** — styled to match **Graphite Focus + Blue Glass** (`#111113` opaque bg, `#F5F5F7` text, `#64A8FF` blue, `JetBrains Mono 12`).

---

## 1. Visual Prompt Anatomy (Two-Line `Starship`)

```text
~/projects/webapp git:main +1 !2 ?1 node v22.22.1 took 3s
❯
```
- **Soft Blue (`#64A8FF`):** Current directory (truncated cleanly to repo root)
- **Lavender (`#B4BEFE`):** Active Git branch
- **Status Tokens:** `+` staged/ahead · `!` modified · `?` untracked · `x` deleted · `=` conflict
- **Green (`#76D7A4`):** Active Python venv / version (`py`), Node.js version (`node`), and `❯` after **success**
- **Red (`#FF6B6B`):** `❯` after **non-zero exit**, read-only `[ro]` marker, root username indicator
- **Yellow (`#F5C96A`):** Command duration (shown only for commands `> 2s`) and SSH `user@host`

---

## 2. Productivity Aliases & Helpers *(Non-Destructive)*

| Alias / Function | Expands To | Notes |
| :--- | :--- | :--- |
| `ll` | `ls -alFh --color=auto` | Detailed human-readable listing |
| `la` | `ls -A --color=auto` | Show hidden files (skip `.` and `..`) |
| `..` / `...` | `cd ..` / `cd ../..` | Quick parent navigation |
| `mkcd <dir>` | `mkdir -p "$1" && cd "$1"` | Create & enter directory |
| `gs` | `git status -sb` | Compact branch & status |
| `ga` | `git add` | Stage files |
| `gcmt` | `git commit` | Commit staged changes |
| `gp` | `git push` | Push commits |
| `glg` | `git log --oneline --decorate --graph -n 20` | Concise visual commit graph |
| `ports` | `ss -tulpn` | Inspect locally listening ports |
| `bat` | `batcat` *(on Ubuntu)* | Syntax-highlighted file viewer |

*(None of `rm`, `sudo`, `cp`, `mv`, or `apt` are overridden.)*

---

## 3. Everyday CS & AI Development Workflows

### Smart Navigation (`zoxide`)
```bash
z Ubuntu       # Jumps straight to ~/Ubuntu-Setup after visiting it once
zi             # Interactive fzf picker over frecent directories
```

### Fast Code Search (`ripgrep` + `bat` + `fzf`)
```bash
rg "TODO"                          # Blazing recursive search (respects .gitignore)
rg -t py "def main"                # Filter Python files only
bat src/main.py                    # Syntax-highlighted read with line numbers
```

### Interactive Fuzzy History & Files (`fzf`)
- **`Ctrl + R`** → Fuzzy-search deduplicated command history
- **`Ctrl + T`** → Fuzzy-insert file path at cursor
- **`Alt + C`** → Fuzzy-`cd` into subdirectory

### Quick Git Flow
```bash
gs
ga src/
gcmt -m "feat: add parser validation"
glg
```

### On-Demand System Monitor (`btop`)
```bash
btop   # CPU cores, RAM, SATA SSD I/O, Wi-Fi & temperatures (press q to quit)
```
