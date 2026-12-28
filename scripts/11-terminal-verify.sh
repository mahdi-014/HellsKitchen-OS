#!/usr/bin/env bash
# HellsKitchen OS — Phase 11 Read-Only Verification & Startup Benchmark
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

echo "=== 1. Terminal Packages ==="
for pkg in zsh zsh-autosuggestions zsh-syntax-highlighting starship zoxide fzf ripgrep bat btop; do
  if dpkg-query -W -f='${Status}\n' "${pkg}" 2>/dev/null | grep -q 'install ok installed'; then
    ok "Package installed: ${pkg}"
  else
    bad "Package missing: ${pkg}"
  fi
done

echo ""
echo "=== 2. Plugin Paths & Executables ==="
for p in \
  /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [[ -f "${p}" ]] && ok "Plugin path exists: ${p}" || warn "Plugin path missing: ${p}"
done
if command -v bat >/dev/null 2>&1 || command -v batcat >/dev/null 2>&1; then
  ok "bat/batcat available: $(command -v bat || command -v batcat)"
else
  bad "Neither bat nor batcat found"
fi

echo ""
echo "=== 3. Configuration & Syntax Validation ==="
ZSH_CFG="/home/mahdi/Ubuntu-Setup/configs/zsh/hellskitchen.zsh"
if command -v zsh >/dev/null 2>&1; then
  zsh -n "${ZSH_CFG}" && ok "Zsh syntax OK: ${ZSH_CFG}" || bad "Zsh syntax error: ${ZSH_CFG}"
  if [[ -f "${HOME}/.zshrc" ]]; then
    cnt="$(grep -cF '# >>> HellsKitchen OS Zsh >>>' "${HOME}/.zshrc" || true)"
    [[ "${cnt}" -eq 1 ]] && ok "~/.zshrc has exactly 1 managed block" || bad "~/.zshrc managed block count = ${cnt}"
    zsh -n "${HOME}/.zshrc" && ok "Zsh syntax OK: ~/.zshrc" || bad "Zsh syntax error: ~/.zshrc"
  else
    warn "~/.zshrc absent"
  fi
else
  warn "zsh not installed yet — skipping zsh syntax check"
fi

if python3 -c "import tomllib; tomllib.load(open('${HOME}/.config/starship.toml','rb'))" 2>/dev/null; then
  ok "Starship TOML valid: ~/.config/starship.toml"
elif python3 -c "import tomllib; tomllib.load(open('/home/mahdi/Ubuntu-Setup/configs/starship/starship.toml','rb'))" 2>/dev/null; then
  warn "Repo starship.toml valid, but ~/.config/starship.toml not installed yet"
else
  bad "Starship TOML invalid"
fi

[[ -f "${HOME}/.local/share/org.gnome.Ptyxis/palettes/hellskitchen-graphite.palette" ]] \
  && ok "Ptyxis palette installed" || warn "Ptyxis palette not installed yet"

echo ""
echo "=== 4. Ptyxis & Login Shell Safety Checks ==="
echo "[INFO] Current login shell (\$SHELL): ${SHELL}"
command -v bash >/dev/null 2>&1 && ok "Bash preserved: $(command -v bash)" || bad "Bash missing!"

if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  warn "DBUS_SESSION_BUS_ADDRESS unset — live Ptyxis GSettings unverified in sandbox."
else
  DEV_UUID="48656c6c734b69746368656e44657631"
  DEV_SCHEMA="org.gnome.Ptyxis.Profile:/org/gnome/Ptyxis/Profiles/${DEV_UUID}/"
  [[ "$(gsettings get org.gnome.Ptyxis font-name)" == "'JetBrains Mono 12'" ]] && ok "Ptyxis font = JetBrains Mono 12" || bad "Ptyxis font mismatch"
  [[ "$(gsettings get org.gnome.Ptyxis interface-style)" == "'dark'" ]] && ok "Ptyxis interface-style = dark" || bad "Ptyxis style mismatch"
  [[ "$(gsettings get "${DEV_SCHEMA}" palette)" == "'HellsKitchen Graphite'" ]] && ok "Dev profile palette = HellsKitchen Graphite" || bad "Dev profile palette mismatch"
  [[ "$(gsettings get "${DEV_SCHEMA}" opacity)" == "1.0" ]] && ok "Dev profile opacity = 1.0 (opaque)" || bad "Dev profile not opaque"
  echo "[INFO] Ptyxis Copy shortcut  : $(gsettings get org.gnome.Ptyxis.Shortcuts copy-clipboard)"
  echo "[INFO] Ptyxis Paste shortcut : $(gsettings get org.gnome.Ptyxis.Shortcuts paste-clipboard)"
  echo "[INFO] Ptyxis profile-uuids  : $(gsettings get org.gnome.Ptyxis profile-uuids)"
fi

echo ""
echo "=== 5. Local Startup Performance Benchmark (Median of 10 runs, no network) ==="
python3 - <<'PY'
import statistics, subprocess, time, shutil

for label, cmd in [("bash", ["bash", "-i", "-c", "exit"]), ("zsh", ["zsh", "-i", "-c", "exit"])]:
    if not shutil.which(cmd[0]):
        print(f"[INFO] {label}: not installed (skipped)")
        continue
    times = []
    for _ in range(10):
        t0 = time.perf_counter()
        subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
        times.append((time.perf_counter() - t0) * 1000.0)
    print(f"[INFO] {label} median startup: {statistics.median(times):.1f} ms (min {min(times):.1f}, max {max(times):.1f})")
PY

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
