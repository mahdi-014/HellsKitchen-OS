# Modular Software Development Architecture — HellsKitchen OS

> Keep the base workstation **lean and fast**. Install **Core Tools** once; install **Project-Specific Tools** strictly *on demand* when a course or project actually requires them.

---

## 1. Already Installed (Verified — Do NOT Reinstall)

| Tool | Installed Version | Source |
| :--- | :--- | :--- |
| **Antigravity IDE** | Installed (`antigravity-app`) | Signed APT (`pkg.dev`) |
| **`git`** | `2.53.0` | Ubuntu APT |
| **`gcc` / `g++`** | `15.2.0` (`build-essential`) | Ubuntu APT |
| **`gdb`** | **`17.1-2ubuntu1`** | Ubuntu APT *(already installed!)* |
| **`make`** | `4.4.1` | Ubuntu APT |
| **`python3`** | `3.14.4` | Ubuntu APT *(system Python — leave clean!)* |
| **`curl` / `wget` / `jq` / `rsync`** | `8.18` / `1.25` / `1.8.1` / `3.5.2` | Ubuntu APT |
| **`Ptyxis`** | `50.1` | Ubuntu APT (default terminal) |

---

## 2. Core Development Stack *(Planned — All Official Ubuntu 26.04 APT Except `uv`)*

| Tool | APT Candidate (`resolute`) | Purpose |
| :--- | :--- | :--- |
| **`gh`** | `2.46.0-4` | GitHub CLI (PRs, issues, repo workflows) |
| **`python3-venv`** | `3.14.3-0ubuntu2` | Isolated per-project Python virtual environments |
| **`python3-pip`** | `25.1.1+dfsg-1ubuntu2` | Pip *(use inside venvs only!)* |
| **`uv`** | Official user-space binary (`~/.local/bin`) | Ultra-fast Python package & venv manager |
| **`nodejs`** | `22.22.1` (**LTS**) | JavaScript / TypeScript runtime |
| **`npm`** | `9.2.0` | Node package manager |
| **`wl-clipboard`** *(optional)* | Ubuntu APT | Wayland clipboard integration |

*JS/TS tooling (`typescript`, `vite`, `eslint`, etc.) should be installed per-project (`npm install -D`), not globally.*

---

## 3. Lightweight Terminal Stack (`Ptyxis`)

| Tool | APT Candidate (`resolute`) | Role |
| :--- | :--- | :--- |
| **`zsh`** | `5.9-8ubuntu3` | Interactive dev shell (keep `/bin/bash` untouched) |
| **`starship`** | `1.22.1-9ubuntu1` | Minimal, fast cross-shell prompt |
| **`fonts-jetbrains-mono`** | `2.304+ds-6` | Coding font (+ **JetBrainsMono Nerd Font** in `~/.local/share/fonts` for icons) |
| **`zoxide`** | `0.9.8-1` | Smart directory jumper (`z`) |
| **`fzf`** | `0.67.0-1` | Fuzzy file, history & command finder |
| **`ripgrep`** | `15.1.0-1ubuntu1` | Fast recursive code search (`rg`) |
| **`bat`** | `0.25.0-5ubuntu1` | Syntax-highlighted file viewer |
| **`btop`** | `1.4.6-2` | On-demand resource/thermal monitor *(not always-on widget)* |

**Startup-time guardrail:** Target `< 100 ms` shell startup; avoid bloated frameworks (skip heavy Oh My Zsh plugin stacks — use lightweight direct sourcing of `zsh-autosuggestions`/`zsh-syntax-highlighting` only if desired, or pure Zsh + Starship!).

---

## 4. Project-Specific Tools *(Deferred — Install ONLY When Needed)*

| Domain | Tools | Isolation Strategy |
| :--- | :--- | :--- |
| **Containers** | Docker Engine + Compose *(or rootless Podman)* | Socket-activated; disable auto-start if unused |
| **Databases** | PostgreSQL, MySQL | Prefer **Docker Compose per project** over always-on host daemons! |
| **DB / API GUIs** | DBeaver / Bruno / Postman / Insomnia | Flatpak on demand |
| **Java** | OpenJDK LTS | APT or SDKMAN! when taking a Java course |
| **Mobile** | Flutter SDK, Android Studio | User-space install; note high disk & RAM usage on 16 GB |
| **ML / Data Science** | PyTorch/scikit-learn/Jupyter | Per-project `uv` venvs (cloud notebooks for heavy GPU training!) |
| **Bangla Dev/Typing** | `ibus-m17n` + `fonts-beng-extra` | Lightweight, native IBus on Wayland (on demand) |

---

## 5. Golden Hygiene Rules

1. **Never** run `sudo pip install` — always use `python3 -m venv` or `uv`.
2. **Never** run databases globally as boot services if a per-project container works.
3. Keep `gcc`, `g++`, `gdb`, and `make` ready for C/C++ CS coursework without bloated IDE suites.
4. Keep **Antigravity** as the primary IDE (avoid installing heavy duplicate IDEs unless a course mandates one).
