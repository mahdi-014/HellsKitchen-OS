# Browser, AI & Developer Privacy Checklist

> Review manually inside each app's settings — **zero profiles, cookies, tokens, or conversations were inspected.**

## Brave Browser
- [ ] Keep **Brave Shields** ON (Standard or Aggressive per site)
- [ ] Disable unnecessary **Brave Rewards / Wallet / Web3 / News** if unused
- [ ] Keep **HTTPS-Only Mode** ON & **Third-party cookies** blocked
- [ ] Keep **hardware acceleration ON** (Intel `iHD` verified) & consider **Memory Saver** for RAM efficiency
- [ ] Review **Site Permissions** (camera, mic, location, notifications = *Ask/Block*)
- [ ] Zero unnecessary extensions installed

## Firefox
- [ ] Keep **Enhanced Tracking Protection** on *Strict* or *Standard*
- [ ] Disable telemetry/data collection in *Privacy & Security* if preferred
- [ ] Keep **HTTPS-Only Mode** ON

## ChatGPT Desktop & Gemini Web App
- [ ] Review **Data Controls / Model Training opt-out** in account settings
- [ ] Never paste API keys, `.env` files, passwords, private keys, or confidential coursework/client data into prompts
- [ ] Keep **no automatic sign-in / no autostart**

## Antigravity App & Antigravity Standalone IDE
- [ ] **Preserve Request Review mode** (never auto-approve arbitrary `sudo` / `rm` / network pushes)
- [ ] Open **specific project folders** instead of your entire `$HOME` directory
- [ ] Keep `.env`, `~/.ssh`, and credentials outside AI workspace contexts

## WhatsApp Web App (Brave Window)
- [ ] Keep **Screen Lock** enabled inside WhatsApp Web settings if using shared spaces
- [ ] Deny unnecessary camera/mic/location prompts until needed for a call

## Developer Hygiene
- [ ] Verify Git commits with `git st` + `git diff` before committing
- [ ] Keep `HIST_IGNORE_SPACE` enabled (prefix sensitive commands with a space!)
- [ ] Use GitHub noreply email (`@users.noreply.github.com`)
- [ ] Store secrets in **GNOME Keyring** or git-ignored `.env` files (keep `.env.example` clean)
