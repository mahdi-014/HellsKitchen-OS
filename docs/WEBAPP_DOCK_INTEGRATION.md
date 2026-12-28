# Independent Web Application Identity & Dock Integration — Phase 19B.2

**Problem:** Custom `hellskitchen-whatsapp.desktop` and `hellskitchen-gemini.desktop` use Brave `--app=https://... --class=...` URL shortcuts. Under **native GNOME Wayland**, Chromium ignores `--class=` for the Wayland `xdg_toplevel` `app_id`, reporting `brave-browser` — so GNOME Shell groups running WhatsApp and Gemini windows under **Brave Browser** in Ubuntu Dock!

**Solution:** Use **Brave's native PWA installer** (`--app-id=<32-char-id>` + `--profile-directory=Default` + `StartupWMClass=crx_<app-id>` / `brave-<app-id>-Default`) so GNOME matches each running window to its **own** desktop entry and **own** independent Dock icon!

*(Zero Electron wrappers, zero Nativefier, zero extra browsers/extensions/Node.js, zero separate profiles, zero X11 forcing, zero sandboxing changes.)*

---

## 1. Step-by-Step Host Workflow (No `sudo`)

### Step 1 — Read-Only Audit
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-webapp-audit.sh
```
Checks whether native Brave PWAs already exist, without touching browser history, messages, cookies, or passwords.

### Step 2 — Install Native Brave PWAs *(Only If Audit Shows `[NONE FOUND]`)*
Preserve your existing Brave profile & logged-in sessions:
1. **WhatsApp:** Open `https://web.whatsapp.com/` in Brave → Menu (`≡`) → **Cast, save, and share** → **Install page as app...** → **Install**.
2. **Gemini:** Open `https://gemini.google.com/` in Brave → Menu (`≡`) → **Cast, save, and share** → **Install page as app...** → **Install**.

Brave automatically creates `~/.local/share/applications/brave-<app-id>-Default.desktop` (with real `--app-id=` and `--profile-directory=Default`).

### Step 3 — Preview & Apply Integration (Shortcut + Dock Slot + Folder + Optional Icon)
```bash
# Preview (read-only)
/home/mahdi/Ubuntu-Setup/scripts/19-webapp-integration.sh --dry-run

# Apply migration (keeps old launchers temporarily so you can verify safely FIRST!)
/home/mahdi/Ubuntu-Setup/scripts/19-webapp-integration.sh --apply --all

# Verify all 6 criteria
/home/mahdi/Ubuntu-Setup/scripts/19-webapp-verify.sh
```
*(Pass `--keep-brave-icon` if you prefer Brave's own generated PWA icons over our verified XDG SVGs; pass `--whatsapp` or `--gemini` to migrate one app at a time.)*

### Step 4 — Live Runtime Verification (Required Before Hiding Old Launchers!)
1. Launch **WhatsApp** (`Super+Shift+W`) and **Gemini** (`Super+Shift+G`).
2. Confirm visually:
   - WhatsApp shows its **own** green Dock icon, independent previews, minimize/restore.
   - Gemini shows its **own** gradient sparkle Dock icon, independent previews, minimize/restore.
   - Regular Brave windows stay grouped under **Brave**.
   - Existing login sessions remain intact.
3. **If either still groups under Brave on Wayland**, inspect its live Wayland `app_id` using GNOME Looking Glass:
   - Press **`Alt+F2`** → type **`lg`** → press **Enter** → click **Windows** tab.
   - Check the exact `wm_class` / `app_id` string reported by the PWA window (commonly `brave-<app-id>-Default` vs `crx_<app-id>`).
   - Report that exact string so `StartupWMClass=` on the generated `.desktop` file can be aligned to match it precisely — **without** installing extra software or disabling Wayland!

### Step 5 — Retire Old Custom Launchers *(ONLY After Visual Confirmation!)*
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-webapp-integration.sh --apply --all --retire-old
```
Adds `NoDisplay=true` to `hellskitchen-whatsapp.desktop` and `hellskitchen-gemini.desktop` (backed up — **never deleted**!). Future runs of `14-gemini-setup.sh` and `15-whatsapp-setup.sh` automatically skip recreating duplicates when native Brave PWAs exist.

---

## 2. Independent Rollback
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-webapp-rollback.sh --whatsapp --dry-run
/home/mahdi/Ubuntu-Setup/scripts/19-webapp-rollback.sh --whatsapp
/home/mahdi/Ubuntu-Setup/scripts/19-webapp-rollback.sh --gemini
/home/mahdi/Ubuntu-Setup/scripts/19-webapp-rollback.sh --all
```
Restores the original launcher state, `Super+Shift+W`/`G` shortcuts, Dock favorite slot, and `Communication` folder entry.

---

*Note: Do NOT claim independent Dock grouping succeeded until visually verified on the live host desktop. Stopping cleanly before Phase 19C.*
