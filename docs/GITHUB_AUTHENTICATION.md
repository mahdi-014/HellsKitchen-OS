# Manual GitHub Authentication Guide (Browser CLI + SSH)

> **Security Rule:** **Never** paste tokens, passwords, or private keys into AI chat, documentation, or commits. Run every authentication command manually in your own terminal.

---

## Option 1 — GitHub CLI Browser Login *(Simplest & Recommended)*

1. Run in your terminal:
   ```bash
   gh auth login
   ```
2. Interactive prompts:
   - What account do you want to log into? → **GitHub.com**
   - Preferred protocol for Git operations? → **SSH** *(if using Option 2)* or **HTTPS**
   - Authenticate Git with your GitHub credentials? → **Yes**
   - How would you like to authenticate? → **Login with a web browser**
3. Copy the one-time code shown in your terminal, press `Enter`, complete login/2FA in Firefox, and paste the code into GitHub's browser page.
4. Verify (credential-safe):
   ```bash
   gh auth status
   ```
   *(Never share token strings or full output if sensitive.)*

---

## Option 2 — Secure Ed25519 SSH Key *(Manual — Never Overwrite Existing Keys!)*

1. **First check if you already have a key** (prints filenames only, never key contents!):
   ```bash
   ls -la ~/.ssh/
   ```
   If `id_ed25519` already exists, **skip step 2** so you don't overwrite it!

2. **Generate a new Ed25519 key with a strong passphrase** *(only if none exists)*:
   ```bash
   ssh-keygen -t ed25519 -C "your-github-noreply-email"
   ```
   *(Use your GitHub noreply email: `Settings → Emails → <ID>+<user>@users.noreply.github.com`.)*

3. **Add the key to `ssh-agent`:**
   ```bash
   eval "$(ssh-agent -s)"
   ssh-add ~/.ssh/id_ed25519
   ```

4. **Upload ONLY the PUBLIC key (`*.pub`) to GitHub:**
   ```bash
   # Print public key (SAFE to copy to GitHub — NEVER copy the file without .pub!)
   cat ~/.ssh/id_ed25519.pub
   ```
   Paste into **GitHub → Settings → SSH and GPG keys → New SSH key** (or `gh ssh-key add ~/.ssh/id_ed25519.pub --title "HellsKitchen-Ubuntu"`).

5. **Test SSH connection (read-only handshake):**
   ```bash
   ssh -T git@github.com
   ```
   Expected response: `Hi <username>! You've successfully authenticated, but GitHub does not provide shell access.`

---

## Privacy Reminder — GitHub Noreply Email
In **GitHub → Settings → Emails**:
- Enable **Keep my email addresses private**
- Enable **Block command line pushes that expose my email**
- Use that noreply address in `./scripts/12-git-identity.sh`!
