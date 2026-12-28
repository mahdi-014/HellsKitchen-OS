# Project Creation Guide (`scripts/new-project.sh`)

> Quickly scaffold clean, isolated projects into `~/Development/` without overwriting files, auto-committing, or installing bloated dependencies.

## Usage
```bash
/home/mahdi/Ubuntu-Setup/scripts/new-project.sh <type> <project-name> [--category <dir>] [--with-agents] [--no-git]
```

## Supported Types & Default Categories
| Type | Template | Default `~/Development/` Category |
| :--- | :--- | :--- |
| `c` | `c-basic` (C17 + Makefile) | `Academic` |
| `cpp` | `cpp-basic` (C++20 + Makefile) | `Academic` |
| `cpp-cmake` | `cpp-cmake` (C++20 + CMake + Ninja) | `Personal` |
| `cp` | `competitive-programming` (ASan/UBSan) | `Practice` |
| `python` | `python-basic` (stdlib + `.venv`) | `Python` |
| `python-uv` | `python-uv` (`pyproject.toml`) | `Python` |
| `javascript` | `javascript-basic` (ESM) | `Web` |
| `typescript` | `typescript-basic` (local `tsc`) | `Web` |
| `node` | `node-backend` (zero-dep HTTP) | `Web` |

## Examples
```bash
# DSA assignment in C++ with AI instructions
/home/mahdi/Ubuntu-Setup/scripts/new-project.sh cpp dsa-lab-01 --category Academic --with-agents

# Competitive programming scratchpad
/home/mahdi/Ubuntu-Setup/scripts/new-project.sh cp cf-round-1000

# Python automation script with AGENTS.md
/home/mahdi/Ubuntu-Setup/scripts/new-project.sh python pdf-helper --with-agents

# Node.js backend API starter
/home/mahdi/Ubuntu-Setup/scripts/new-project.sh node api-demo
```

## Built-In Safety Guarantees
- Rejects invalid names & path traversal (`../`, `/`, spaces, leading `-`)
- Refuses to overwrite existing directories
- Prompts before running `git init` (never commits or pushes)
- Never auto-downloads dependencies
