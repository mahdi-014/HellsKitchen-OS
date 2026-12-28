# AI-First Developer Workflow — HellsKitchen OS *(Updated Phase 14)*

> **Stack:** **Antigravity App** *(primary agent, preserved `2.43.1`)* + **Antigravity Standalone IDE** + **Official ChatGPT Desktop** + **Gemini Web App (Brave)** + **Brave Stable** + **Obscura Headless Browser** *(one-shot automation CLI)* + **`~/AI-Workspace/`** *(15 reusable prompts)*.  
> **Policy:** Cloud-based AI — **zero Ollama, zero local LLMs, zero background AI daemons.**

---

## 1. Role Separation (Zero Duplication)

| Tool | Primary Role | Shortcut |
| :--- | :--- | :--- |
| **Antigravity App** (`antigravity-app`) | Primary agentic AI workspace *(existing, preserved)* | `Super + Shift + A` |
| **Antigravity Standalone IDE** (`antigravity`) | Dedicated editor-first IDE *(separate product)* | `Super + Shift + I` |
| **ChatGPT Desktop** | Official OpenAI Linux desktop (chat + Codex) | `Super + Shift + C` |
| **Gemini Web App** | Brave `--app=` window for `gemini.google.com` | `Super + Shift + G` |
| **GitHub** | Repos, PRs, issues (`gh` HTTPS keyring auth active!) | `Super + Shift + H` |
| **Obscura** | Headless local rendering, screenshots, PDFs, permitted testing | CLI (`~/.local/bin/obscura`) |
| **`~/AI-Workspace/`** | Reusable prompt templates, notes, experiments | `Files` / `z AI-Workspace` |

## 2. Recommended Dual-1080p AI Layout
- **External Monitor (`HDMI-A-2`):** Antigravity App / Antigravity IDE / coding terminal
- **Laptop Display (`eDP-1`):** Brave (docs/localhost/AI web), ChatGPT Desktop, or Gemini Web App

## 3. Safety & Credential Hygiene
- Review `git diff` before every commit ([AI_GIT_SAFETY.md](file:///home/mahdi/Ubuntu-Setup/docs/AI_GIT_SAFETY.md)).
- Never paste API keys, passwords, tokens, or `.env` files into prompts, docs, or chat.
- Launch AI apps **on demand** (zero autostart!).
- Use Obscura strictly on authorized/local targets — zero cookies, zero stealth, zero listeners.

*(See [AI_APPLICATIONS.md](file:///home/mahdi/Ubuntu-Setup/docs/AI_APPLICATIONS.md), [AI_PRODUCTIVITY_GUIDE.md](file:///home/mahdi/Ubuntu-Setup/docs/AI_PRODUCTIVITY_GUIDE.md), [AI_PROMPT_INDEX.md](file:///home/mahdi/Ubuntu-Setup/docs/AI_PROMPT_INDEX.md), and [OBSCURA_GUIDE.md](file:///home/mahdi/Ubuntu-Setup/docs/OBSCURA_GUIDE.md).)*
