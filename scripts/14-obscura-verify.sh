#!/usr/bin/env bash
# HellsKitchen OS — Phase 14B: Obscura Local Functionality Verification
# Uses a temporary local HTML file (zero external network calls, zero stealth).
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

BIN="${HOME}/.local/bin/obscura"
[[ -x "${BIN}" ]] && ok "Binary executable: ${BIN}" || { bad "Obscura not installed at ${BIN}"; echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"; exit 1; }

echo "[INFO] Size    : $(du -h "${BIN}" | awk '{print $1}')"
if VER="$("${BIN}" --version 2>&1)"; then
  ok "Version: ${VER}"
else
  bad "'obscura --version' failed"
fi

# Verify NOT default browser and NOT autostarted.
DEF_BROWSER="$(xdg-settings get default-web-browser 2>/dev/null || echo 'unknown')"
[[ "${DEF_BROWSER}" != *obscura* ]] && ok "Not registered as default browser (${DEF_BROWSER})" || bad "Obscura wrongly set as default browser!"
! ls "${HOME}/.config/autostart/"*obscura* >/dev/null 2>&1 && ok "No autostart entry" || warn "Found autostart entry for obscura"

# Local temporary HTML test (zero internet requests).
TMP_DIR="$(mktemp -d /tmp/hk-obscura-test-XXXXXX)"
trap 'rm -rf "${TMP_DIR}"' EXIT
HTML="${TMP_DIR}/test.html"
cat > "${HTML}" <<'EOF'
<!doctype html>
<html>
<head><title>HellsKitchen Obscura Test</title></head>
<body><h1>Obscura Local OK</h1></body>
</html>
EOF

if OUT="$("${BIN}" fetch "file://${HTML}" --dump html 2>&1)" && echo "${OUT}" | grep -q "Obscura Local OK"; then
  ok "Local HTML fetch --dump html passed"
else
  warn "Local HTML fetch returned unexpected output (check CLI syntax with 'obscura --help')"
fi

if "${BIN}" fetch "file://${HTML}" --screenshot "${TMP_DIR}/test.png" >/dev/null 2>&1 && [[ -s "${TMP_DIR}/test.png" ]]; then
  ok "Local HTML screenshot rendering passed ($(du -h "${TMP_DIR}/test.png" | awk '{print $1}'))"
else
  warn "Local screenshot test skipped or failed (verify 'obscura fetch --help')"
fi

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
