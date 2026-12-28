#!/usr/bin/env bash
# HellsKitchen OS Recovery Module — Curated Applications Report & Safe Install Guide
# Reads manifests/applications.json (NEVER blindly installs all 1754 dpkg packages!).
# Always read-only guidance — never downloads unverified installers or grants auto setuid.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="${SCRIPT_DIR}/../manifests/applications.json"

python3 - "${MANIFEST}" <<'PY'
import json, os, shutil, subprocess, sys

m = json.load(open(sys.argv[1]))
cats = m["categories"]

def installed_apt(pkg):
    r = subprocess.run(["dpkg-query", "-W", "-f=${Status}", pkg], text=True, capture_output=True)
    return "install ok installed" in r.stdout

print("[applications] Curated Application Status & Official Install Policy")
print(f"  Target baseline: {m['baseline_os']} / GNOME {m['baseline_gnome']}")

print("\n  === Essential APT Packages ===")
missing_apt = []
for p in cats["essential"]["apt"]:
    ok = installed_apt(p)
    print(f"    [{'OK' if ok else 'MISS'}] {p}")
    if not ok: missing_apt.append(p)
if missing_apt:
    print(f"    Install command: sudo apt install {' '.join(missing_apt)}")

print("\n  === AI & Productivity ===")
for item in cats["ai_and_productivity"]["official_apt_or_deb"]:
    print(f"    [{'OK' if installed_apt(item['id']) else 'MISS'}] {item['id']} ({item['method']} — {item['source']})")
for item in cats["ai_and_productivity"]["manual_protected_tarball"]:
    target = os.path.expandvars(item["target"])
    present = os.path.exists(target)
    print(f"    [{'OK' if present else 'MISS'}] {item['id']} -> {target} ({item['source']})")
    if item["id"] == "antigravity-ide":
        print("           Policy: Use scripts/19-ide-repair.sh (AppArmor userns primary, chrome-sandbox 0755, NO auto setuid!)")

print("\n  === Manual Brave PWAs (Install Inside Brave After Login) ===")
for pwa in cats["ai_and_productivity"]["manual_brave_pwas"]:
    print(f"    - {pwa['name']}: {pwa['url']} ({pwa['note']})")

print("\n  === Daily Applications ===")
for p in cats["daily_applications"]["official_apt"]:
    print(f"    [{'OK' if installed_apt(p) else 'MISS'}] {p} (official APT)")
for item in cats["daily_applications"]["official_deb"]:
    print(f"    [{'OK' if installed_apt(item['id']) else 'MISS'}] {item['id']} ({item['source']})")
for item in cats["daily_applications"]["manual_tarball"]:
    target = os.path.expandvars(item["target"])
    print(f"    [{'OK' if os.path.exists(target) else 'MISS'}] {item['id']} -> {target} ({item['source']})")

print("\n  === Hardware-Specific (Verify GPU Vendor Before Installing!) ===")
print(f"    {', '.join(cats['hardware_specific']['apt'])} — {cats['hardware_specific']['note']}")

print("\n  === Intentionally Deferred / Cancelled ===")
for d in cats["deferred"]:
    print(f"    [DEFERRED] {d}")
for c in cats["cancelled"]:
    print(f"    [CANCELLED] {c}")
PY
