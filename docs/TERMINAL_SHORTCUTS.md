# Terminal Shortcuts Reference — Ptyxis & Zsh

> Preserves your existing **macOS-inspired Ptyxis shortcuts** (`Ctrl+C`, `Ctrl+V`, `Ctrl+A`) verified from your baseline backup.

---

## 1. Ptyxis Window & Clipboard Shortcuts *(Preserved)*

| Shortcut | Action |
| :--- | :--- |
| **`Super + Enter`** | Open Ptyxis *(Phase 10; `Ctrl+Alt+T` preserved)* |
| **`Ctrl + C`** | Copy selection *(custom user binding preserved)* |
| **`Ctrl + V`** | Paste clipboard *(custom user binding preserved)* |
| **`Ctrl + A`** | Select all *(custom user binding preserved)* |
| **`Ctrl + Shift + T`** | New tab |
| **`Ctrl + Shift + W`** | Close tab |
| **`Ctrl + Tab` / `Ctrl + Shift + Tab`** | Next / previous tab |
| **`Ctrl + Shift + N`** | New terminal window |
| **`Ctrl + Plus / Minus / 0`** | Zoom in / out / reset font size |
| **`Ctrl + Shift + F`** | Find in terminal scrollback |

> [!TIP]
> Since **`Ctrl+C`** is bound to Copy in your Ptyxis profile, use `Ctrl+Shift+C` (or Ptyxis's smart copy-when-selected behavior) — sending SIGINT still works automatically whenever no text is selected!

---

## 2. Zsh Line Editing & Navigation

| Shortcut | Action |
| :--- | :--- |
| **`Ctrl + R`** | Fuzzy history search (`fzf`) |
| **`Ctrl + T`** | Fuzzy file finder (`fzf`) |
| **`Alt + C`** | Fuzzy directory jump (`fzf`) |
| **`Ctrl + Left / Right`** | Jump backward / forward by word |
| **`Right Arrow` / `End`** | Accept inline autosuggestion |
| **`Home` / `End`** | Start / end of command line |
| **`Tab`** | Case-insensitive menu completion |
| **`Ctrl + L`** | Clear screen |
| **`Ctrl + D`** | Exit shell |
| **`Leading Space + cmd`** | Exclude command from history (`HIST_IGNORE_SPACE`) |
