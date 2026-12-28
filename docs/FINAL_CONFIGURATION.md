# Authoritative Final Configuration — HellsKitchen OS (Pre-Phase 20)

Single source of truth capturing the **final approved** workstation state through Phase 19D (superseding all earlier experimental or historical settings).

| Domain | Final Approved Configuration |
| :--- | :--- |
| **OS / Desktop** | Ubuntu `26.04.1 LTS` (`resolute`), Kernel `7.0.0-56-generic`, GNOME Shell `50.1`, Wayland |
| **Hardware** | Walton Tamarind EX7 Pro · `i7-10510U` (4C/8T) · Intel UHD Comet Lake GT2 (`iHD` VA-API) · `16 GB` class RAM · `512 GB` SATA SSD · Dual `1920×1080` (`HDMI-2` primary + `eDP-1`) |
| **Visual Identity** | **Graphite Focus + Blue Glass** · Graphite Blue wallpaper · `Papirus-Dark` icons · `Bibata-Modern-Ice` (`24px`) cursor · `Inter 11` UI / `JetBrains Mono 11` code / `Noto Sans & Serif Bengali` |
| **Dock & Glass** | Floating built-in Ubuntu Dock (`42px`, `#1c2434` @ `0.64`, `#64a8ff` dot, intellihide, **`minimize-or-previews`**, middle-click `'launch'`) · Blur my Shell v81 static blur on panel + dock ONLY |
| **Window Controls & UX** | **Native right-side `:minimize,maximize,close`** *(custom traffic-light CSS removed)* · Smart placement (`center-new-windows=false`) · Current-workspace tiling popup · Persistent `2px` `#64A8FF` active window outline (Tiling Assistant `focus-hint=3`) · Native `edge-tiling=false` |
| **Displays & Scaling** | **User-managed** display scaling & dual-monitor layout (obsolete mandatory `125%` check retired) |
| **Touchpad & Mouse** | `FTCS1000` clickpad: tap-to-click, tap-and-drag, 2-finger scroll, **`click-method='fingers'`**, **`accel-profile='adaptive'`**, `natural-scroll=true`, `speed=0.0`, `disable-while-typing=true` · External mice untouched & independent |
| **App Grid & PWAs** | Native GNOME folders (`Development`, `Productivity`, `Communication`, `Utilities`, `System`, skipping `<2` visible) · Native Brave PWAs for WhatsApp & Gemini (1 visible launcher each, old hidden `NoDisplay=true`, custom verified SVGs) |
| **File Manager** | `nautilus 1:50.2.2` + `gnome-sushi 50.0` · **10 sidebar bookmarks** (5 workspace bookmarks, 0 duplicates) · List-view preserved · Double-click, natural sort, hidden off (`Ctrl+H`), path bar (`Ctrl+L`), Trash safe |
| **Language** | English primary + **`ibus-avro`** Bangla phonetic · `Super+Space` switching · `Noto Sans/Serif Bengali` verified |
| **Terminal & Git** | `Ptyxis 50.1` + `Zsh 5.9` (`69.1 ms`) + `Starship 1.22.1` + `zoxide`/`fzf`/`ripgrep`/`bat`/`btop` · **Bash kept as `$SHELL`** · `git 2.53.0` + `gh 2.46.0-4` HTTPS keyring auth |
| **AI & Daily Apps** | `antigravity-app 2.43.1` (`/opt/Antigravity/`) · **Antigravity Standalone IDE** (`/opt/antigravity-ide/`, AppArmor `userns`, `chrome-sandbox 0755`) · Brave (default) · ChatGPT Desktop · Firefox · Obscura · ONLYOFFICE · Obsidian + Vault · VLC · LocalSend · Telegram |
| **Shortcuts** | `Super+Enter` Terminal · `Super+E` Files · `Super+B` Browser · `Super+H` Minimize · `Alt+F4` Close · `Super+Shift+{A,I,C,G,H,O,W,T,L,S}` · `Super+Left/Right/Up/Down` Tiling · `Super+Shift+Left/Right` Monitor move · `Super+Space` Language |
| **Security & Power** | UFW enabled (deny in / allow out / routed disabled / log low) · AppArmor active + `antigravity-app` & `antigravity-ide` profiles · `unattended-upgrades` enabled · `power-profiles-daemon` balanced (`0.30%` idle CPU, zero risky tweaks) |
| **Audio** | Untouched (built-in speakers work; C-Media USB sound card preserved) |
| **Deferred** | Phase 13 (on-demand dev environment), Clipboard Indicator |
| **Unresolved Security** | Intel GDS (`06-8e-0c`, `0x100`), MMIO SMT exposure, Secure Boot disabled (`Setup Mode`) |
