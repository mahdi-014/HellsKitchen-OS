# Clipboard Indicator Privacy Guide — HellsKitchen OS

**Extension:** Tudmotu's Clipboard Indicator (`https://extensions.gnome.org/extension/779/clipboard-indicator/`, v71+ supports **GNOME 50**).

## Settings Applied by `scripts/15-clipboard-setup.sh`
- **History limit:** `30` items (`history-size=30`)
- **Top panel:** Icon-only (`display-mode=0`) — **never shows copied text on the panel**
- **Persistent disk history:** Disabled (`cache-only-favorites=true`)
- **Image caching:** Disabled (`cache-images=false`)
- **Plain text:** Preferred (`strip-text=true`)
- **Auto-cleanup on boot/login:** Enabled (`clear-on-boot=true`)

## Important Privacy Limitations
- **RAM exposure:** Even with persistent disk caching disabled, copied passwords or API keys remain in active clipboard memory until overwritten or cleared.
- **Password managers:** Always turn ON **Private Mode** inside the Clipboard Indicator menu *before* copying passwords/tokens, or clear history right after pasting.
- **Shortcut conflict:** **`Super + V`** is already used by GNOME's notification tray (`toggle-message-tray`). Leave `Super + V` intact and bind **`Super + Shift + V`** (or `Ctrl + Alt + V`) inside Clipboard Indicator preferences.
