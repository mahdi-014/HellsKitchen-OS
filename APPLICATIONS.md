# Applications & Software Matrix — HellsKitchen OS *(Updated)*

> **Principle:** Lean, zero-duplicate workstation tailored for a **CS student & AI-first developer**. Install **Core Tools** once; defer **Project-Specific Tools** until actually required.

---

## 1. Already Installed (Do NOT Reinstall)

| Category | Package / App | Version | Notes |
| :--- | :--- | :--- | :--- |
| **Primary AI IDE** | `antigravity-app` | Installed | Signed APT (`pkg.dev`) — primary agentic workspace |
| **Browser** | `firefox` | `154.0-1` | Default Snap (pair with cloud AI workflows) |
| **Terminal** | `ptyxis` | `50.1` | Native GTK4 GPU-accelerated terminal |
| **Files** | `nautilus` | `50.2.2` | Default GNOME Files |
| **C/C++ & VCS** | `git`, `gcc`, `g++`, **`gdb`**, `make`, `build-essential` | `2.53` / `15.2` / **`17.1`** / `4.4.1` | Ready for CS coursework |
| **Python** | `python3` | `3.14.4` | System Python (keep clean!) |
| **Core CLI** | `curl`, `wget`, `jq`, `rsync`, `zip`, `unzip` | Current | Ready |
| **Audio** | `pipewire`, `wireplumber`, `alsa-utils` | `1.6.2` / `0.5.13` | **Working — DO NOT touch** |

---

## 2. Recovery, Graphics & Core System (Pending Approval)

| Package | APT Candidate (`resolute`) | Classification | Notes |
| :--- | :--- | :--- | :--- |
| `timeshift` | `25.12.4-1` | **Required (Recovery)** | `RSYNC` snapshots for `ext4` (also pulls `mesa-utils` & `lm-sensors`) |
| `intel-media-va-driver-non-free` | `26.1.2+ds1-1` | **Required (Perf/Battery)** | Intel Comet Lake `iHD` hardware video decode/encode |
| `vainfo` | `2.22.0+ds1-2build1` | **Required (Verify)** | Verifies VA-API codec profiles |
| `mesa-utils` | `9.0.0-2build1` | Optional (Verify) | `glxinfo -B` *(pulled by `timeshift`)* |
| `vulkan-tools` | `1.4.341.0+dfsg1-1` | Optional (Verify) | `vulkaninfo --summary` |
| `gnome-tweaks` | Ubuntu APT | Recommended (Design) | Font, cursor, icon, left window button control |
| `gnome-shell-extension-manager` | Ubuntu APT | Recommended (Design) | Only if installing GNOME 50-verified extensions |

*Note: `/usr/sbin/aa-status` is **already installed** — no extra package needed for AppArmor status.*

---

## 3. Core Typography, Terminal & Developer Stack (Official Ubuntu `resolute` APT)

| Package | Candidate | Role |
| :--- | :--- | :--- |
| `fonts-inter` | `4.1+ds-1` | macOS-inspired clean UI font |
| `fonts-jetbrains-mono` | `2.304+ds-6` | Coding font (+ Nerd Font in `~/.local/share/fonts`) |
| `zsh` | `5.9-8ubuntu3` | Lightweight interactive dev shell |
| `starship` | `1.22.1-9ubuntu1` | Fast minimal prompt |
| `zoxide` | `0.9.8-1` | Smart directory jump |
| `fzf` | `0.67.0-1` | Fuzzy finder |
| `ripgrep` | `15.1.0-1ubuntu1` | Fast code search |
| `bat` | `0.25.0-5ubuntu1` | Syntax-highlighted viewer |
| `btop` | `1.4.6-2` | On-demand resource monitor |
| `gh` | `2.46.0-4` | GitHub CLI |
| `python3-venv` | `3.14.3-0ubuntu2` | Isolated Python virtual environments |
| `python3-pip` | `25.1.1+dfsg-1ubuntu2` | Pip inside venvs |
| `uv` | Official user-space binary | Fast Python manager |
| `nodejs` | `22.22.1` (**LTS**) | JS/TS runtime |
| `npm` | `9.2.0` | Node package manager |

---

## 4. Deferred Project-Specific Tools *(Do NOT Pre-Install)*

Install only when a specific CS course or project needs them:
- **Containers / DBs:** Docker Engine + Compose (or rootless Podman), PostgreSQL, MySQL *(prefer Compose containers over host daemons)*
- **Languages / Mobile:** Java (OpenJDK), Flutter, Android Studio
- **GUIs:** API tester (Bruno/Postman), DB client (DBeaver)
- **ML / Data:** Per-project `uv` venvs (prefer cloud GPUs for training)
- **Bangla Input:** `ibus-m17n` + `fonts-beng-extra` (when needed)

---

## 5. Explicitly Avoided

- ❌ **Ollama / local LLMs / large local AI weights**
- ❌ Duplicate AI desktop clients or duplicate IDEs/browsers/terminals
- ❌ `tlp` (conflicts with `power-profiles-daemon`)
- ❌ Heavy live wallpaper daemons or always-on desktop monitoring widgets
- ❌ `i965-va-driver` (legacy pre-Gen9.5 Intel driver)
- ❌ Audio reconfiguration tools/tweaks (existing audio works!)
