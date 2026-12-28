# Obscura Headless Browser Guide — HellsKitchen OS

> **Authorized Exception:** Installed strictly as a lightweight, user-level single binary (`~/.local/bin/obscura`) — **zero Rust/Cargo/Node/Python, zero daemon, zero dock icon, zero default browser registration, zero stealth/evasion features.**

---

## 1. Official Source & Variant
- **Repository:** https://github.com/h4ckf0r0day/obscura
- **Releases:** https://github.com/h4ckf0r0day/obscura/releases
- **Selected Variant:** **`obscura-x86_64-linux.tar.gz`** *(standard precompiled Linux x86_64 binary **with rendering support**; NOT `-no-render` and NOT `-stealth`!)*
- **Compatibility:** Requires `glibc 2.35+` (Ubuntu 26.04.1 satisfies this easily).
- **Selected Version / Exact Size / Disk Usage:** Printed live during `14-obscura-install.sh` and `14-obscura-verify.sh` *(cannot be pre-measured offline inside sandbox).*
- **Installation Path:** `~/.local/bin/obscura`

## 2. Safe Integrity-Verified Installation
```bash
# Downloads latest official tarball, prints actual SHA-256, and REFUSES install until matched!
/home/mahdi/Ubuntu-Setup/scripts/14-obscura-install.sh

# Or pass a local tarball + published SHA-256 hash directly:
/home/mahdi/Ubuntu-Setup/scripts/14-obscura-install.sh --file ~/Downloads/obscura-x86_64-linux.tar.gz --sha256 <PUBLISHED_HASH>
```

## 3. Local Verification & Basic Usage
```bash
# Runs local file:///tmp/.../test.html (zero network, zero cookies!)
/home/mahdi/Ubuntu-Setup/scripts/14-obscura-verify.sh

# Direct CLI examples (authorized targets only):
obscura --version
obscura fetch https://example.com --dump html
obscura fetch https://example.com --eval "document.title"
obscura fetch https://example.com --screenshot page.png
obscura fetch https://example.com --pdf page.pdf
```

## 4. Safety & Ethics Rules
- Do **not** import browser cookies, credentials, or authenticated sessions.
- Do **not** enable persistent background servers or remote debugging listeners.
- Do **not** use stealth, detection evasion, or access-control bypasses.
- Use only on local dev apps, authorized test sites, and permitted pages.

## 5. Safe Removal
```bash
rm -f ~/.local/bin/obscura
```

## 6. Deferred Future Integrations
MCP integration, Playwright, and Puppeteer remain **deferred** until explicitly requested.
