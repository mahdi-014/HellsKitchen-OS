# Development Environment Overview — HellsKitchen OS

> Modular, isolated, zero-bloat workstation tailored for a **Computer Science student & AI-assisted developer** on **Ubuntu 26.04.1 LTS**.

---

## Architecture Summary

| Domain | Strategy | Global Footprint |
| :--- | :--- | :--- |
| **C / C++** | System `gcc`/`g++ 15.2`, `gdb 17.1`, `make`, `cmake 4.2`, `ninja`, `pkg-config` | Minimal, no global flag overrides |
| **Python** | System `python3 3.14.4` untouched + **per-project `.venv`** (optional upstream `uv`) | Zero global pip installs |
| **JavaScript / TS** | Official Ubuntu **`nodejs 22.22.1 LTS`** + `npm 9.2` + **per-project `node_modules/`** | Zero global npm frameworks |
| **Database** | **`sqlite3 3.46.1` CLI** (embedded files only) | Zero background DB servers |
| **VCS / AI** | `git 2.53`, `gh 2.46` (HTTPS keyring), **Antigravity** + reusable `AGENTS.md` | Zero extra AI clients/LLMs |
| **Deferred (On Demand)** | Docker/Compose, PostgreSQL, MySQL, Java, Flutter, Android Studio, ML | **Not installed** |

---

## Isolation Golden Rules
1. Never run `sudo pip install` or `pip install --break-system-packages`.
2. Never run `sudo npm install -g` for frameworks (`react`, `vite`, `next`, `typescript`, `eslint`, `prettier`, `express`).
3. Keep `~/Development/` organized by domain (`Academic`, `Personal`, `Web`, `Python`, `AI`, `OpenSource`, `Practice`, `Playground`).
4. Never commit `.env` or secrets — keep `.env.example` with placeholders only.
