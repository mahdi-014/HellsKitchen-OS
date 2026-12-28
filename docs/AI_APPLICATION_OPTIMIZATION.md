# AI & Browser Application Optimization — HellsKitchen OS

> Measured host PSS showed **Brave (`1,599 MiB`, 13 procs)** and **ChatGPT (`1,445 MiB`, 13 procs)** are the two largest memory consumers — **3.0 GiB combined** — yet `MemAvailable` is still a huge **`9.5 GiB`**. Focus on *idle CPU & battery*, not chasing lower RAM artificially!

---

## Manual, Zero-Risk Settings *(Preserves Active AI Chats & Logins)*

### 1. Brave Browser *(No Extensions Needed)*
- **Evidence:** `1,599 MiB` PSS (13 procs); top CPU rows included 3 Brave processes.
- **Action:** `brave://settings/system`:
  - Turn **Memory Saver: ON** *(add your active localhost/AI/download sites to "Always keep these sites active" so live AI generation is never interrupted!)*.
  - Keep **Use graphics acceleration when available: ON** (uses verified Intel `iHD` VA-API).
  - Turn **Continue running background apps when Brave is closed: OFF**.
- **Risk / Rollback:** Zero risk; toggle back anytime inside `brave://settings/system`.

### 2. ChatGPT Desktop
- **Evidence:** `1,445 MiB` PSS (13 procs); single process hit `24.7%` lifetime `%CPU` in audit snapshot.
- **Action:** Keep open only when actively chatting; quit cleanly (`Ctrl+Q` / tray Quit) when done instead of leaving it idling on battery.
- **Risk / Rollback:** Zero risk; reopen with `Super + Shift + C`.

### 3. Antigravity App & Antigravity Standalone IDE
- **Evidence:** Antigravity App `698 MiB` + `language_server` `400 MiB` + `codex` `231 MiB` (`~1.3 GiB` total while active — normal for agentic coding!).
- **Action:** Open **one project folder** at a time (never your entire `$HOME`) so `language_server` indexes minimally. Close Antigravity IDE when only using Antigravity App (and vice versa).
- **Risk / Rollback:** Zero risk.

### 4. Gemini & WhatsApp Brave Web Apps
- Share Brave's existing browser engine (no duplicate Electron runtime!). Close their windows when not needed to stop JS timers/WebSockets on battery.

### 5. Telegram Desktop, Obsidian & ONLYOFFICE
- **Telegram:** Settings → Advanced → verify *Launch Telegram when system starts* is **OFF** and close from tray when not messaging.
- **Obsidian:** Already lean (no community plugins, no sync).
- **ONLYOFFICE:** Open on demand; zero background service installed.

*(Zero browser profiles, cookies, auth data, or hardware acceleration settings modified.)*
