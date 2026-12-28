# Antigravity Standalone IDE Sandbox Repair

**Confirmed Error:** `FATAL:sandbox/linux/suid/client/setuid_sandbox_host.cc:166` — SUID sandbox helper `/home/mahdi/.local/opt/antigravity-ide/chrome-sandbox` not configured correctly (`Trace/breakpoint trap`, core dump).

---

## 1. Root Cause (Verified in Sandbox)

- Ubuntu `26.04.1 LTS` enforces **`kernel.apparmor_restrict_unprivileged_userns = 1`**.
- The **working Antigravity App** (`/opt/Antigravity/antigravity-app`, APT package `antigravity-app`) works cleanly because:
  1. It lives in root-protected `/opt/Antigravity/`.
  2. It ships `/etc/apparmor.d/antigravity-app` granting `userns,` specifically to `/opt/Antigravity/antigravity-app`.
- The **manually extracted Standalone IDE** (`/home/mahdi/.local/opt/antigravity-ide/antigravity-ide`) has **no** AppArmor `userns` profile, so Chromium falls back to the SUID `chrome-sandbox` helper — which is user-owned inside `~/.local/opt/` (a user-writable directory). Chromium rightly aborts.

**Why we refuse unsafe shortcuts:**
- Never `chown root:root` / `chmod 4755` a helper inside user-writable `~/.local/opt/` (privilege-escalation risk).
- Never add `--no-sandbox`, disable AppArmor, or change `kernel.apparmor_restrict_unprivileged_userns`.
- Never run the IDE as root, never use `chmod 777`, and never touch `/opt/Antigravity/`.

---

## 2. Official Source Note

Google's official download portal is https://antigravity.google/download/.  
Currently, Google's signed APT repository configured on this machine (`antigravity-app.list`) provides **`antigravity-app`** only — so for a separate Standalone IDE archive (`.tar.gz`), our **least-privilege repair strategy** is:
1. Install the verified official archive into root-protected **`/opt/antigravity-ide`** (`root:root`, dirs `755`, files non-user-writable).
2. Install a minimal **`/etc/apparmor.d/antigravity-ide`** `userns` profile mirroring Google's own `/etc/apparmor.d/antigravity-app`.
3. **Keep `chrome-sandbox` as `root:root` mode `0755` (NO setuid bit!)** and test launching with the user-namespace sandbox first.
4. Only consider the explicit **`--enable-setuid-fallback`** (`4755`, requiring separate `YES_SETUID` confirmation) if the namespace sandbox fails.

> **Checksum honesty:** Passing `--sha256 <hex>` performs **independent verification against a publisher checksum**. Without `--sha256`, the script prints the **locally calculated SHA-256 ONLY** and explicitly warns that it is not independently verified.

*(If Google releases a separate `antigravity` IDE `.deb` with zero path conflicts against `antigravity-app`, [19-ide-repair.sh](file:///home/mahdi/Ubuntu-Setup/scripts/19-ide-repair.sh) also supports `--source <ide.deb>` with automatic conflict checks and APT simulation!)*

---

## 3. Exact Host Execution Commands

### Step 1 — Read-Only Diagnostics (No `sudo`)
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-ide-diagnostics.sh
```

### Step 2 — Preflight Dry-Run with Official Archive (No `sudo`)
Download the official Linux x64 Antigravity Standalone IDE archive from https://antigravity.google/download/ into `~/Downloads/`, then preview:
```bash
# Add --sha256 <expected_hex> whenever upstream publishes a checksum!
/home/mahdi/Ubuntu-Setup/scripts/19-ide-repair.sh --dry-run --source ~/Downloads/<official-ide-archive>
```

### Step 3 — Apply Protected Least-Privilege Install (Normal User — Prompts `YES` + `sudo` Only for `/opt` & AppArmor)
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-ide-repair.sh --apply --source ~/Downloads/<official-ide-archive>
```
This keeps `chrome-sandbox` at **`root:root 0755` (no setuid bit)**, loads `/etc/apparmor.d/antigravity-ide` (`userns,`), preserves `/opt/Antigravity/antigravity-app`, `~/.local/opt/antigravity-ide`, user data, extensions, auth sessions, dock order, and `Super+Shift+A` — and updates `~/.local/share/applications/antigravity-ide.desktop` + `Super+Shift+I` to `/opt/antigravity-ide/antigravity-ide` (zero `--no-sandbox`).

### Step 4 — Verify & Test User-Namespace Sandbox Launch (No `sudo`)
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-ide-verify.sh --launch-test
```
Then open **Antigravity IDE** normally (`Super+Shift+I` or dock) and confirm the window renders cleanly without sandbox errors. *(Do **not** grant setuid `4755` if this works!)*

### Optional Fallback *(ONLY If Namespace Sandbox Fails!)*
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-ide-repair.sh --apply --enable-setuid-fallback --source ~/Downloads/<official-ide-archive>
```
Prompts a separate **`YES_SETUID`** confirmation before setting `4755` on `/opt/antigravity-ide/chrome-sandbox`.

### Step 5 — Remove Traffic-Light Colours Only (Keep Native Right-Side `:minimize,maximize,close`)
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-window-controls-rollback.sh --colors-only
```
Reopen GTK apps afterward. Display scaling and multitasking improvements remain untouched.

### Step 6 — Optional Cleanup *(ONLY After Confirming New IDE Launches Cleanly!)*
```bash
rm -rf ~/.local/opt/antigravity-ide
```

---

## 4. Future Update Procedure
Standalone `.tar.gz` installs do **not** auto-update. When a newer official IDE tarball is released at https://antigravity.google/download/, simply re-run:
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-ide-repair.sh --apply --source ~/Downloads/<new-ide-archive>
/home/mahdi/Ubuntu-Setup/scripts/19-ide-verify.sh --launch-test
```
It automatically moves the previous `/opt/antigravity-ide` to `/opt/antigravity-ide.bak-<timestamp>` before placing the new build atomically. Remove old `.bak-*` folders once verified.

---

## 5. Rollback
```bash
/home/mahdi/Ubuntu-Setup/scripts/19-ide-rollback.sh          # dry-run preview
/home/mahdi/Ubuntu-Setup/scripts/19-ide-rollback.sh --apply  # prompts YES
```
Restores the previous `.desktop` launcher, `Super+Shift+I` command, AppArmor profile, and prior `/opt/antigravity-ide` backup without touching `antigravity-app` or `~/.local/opt/antigravity-ide`.
