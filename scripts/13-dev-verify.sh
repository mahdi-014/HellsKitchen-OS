#!/usr/bin/env bash
# HellsKitchen OS — Phase 13 Strict Isolated Verification Suite
# Never hides errors, checks every command exit code, uses /tmp only.
# Never modifies existing repositories, global pip/npm, or Git config.
set -uo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "[PASS] $*"; PASS=$((PASS + 1)); }
bad()  { echo "[FAIL] $*"; FAIL=$((FAIL + 1)); }
warn() { echo "[WARN] $*"; WARN=$((WARN + 1)); }

TMP_ROOT="$(mktemp -d /tmp/hk-phase13-verify-XXXXXX)"
trap 'rm -rf "${TMP_ROOT}"' EXIT

echo "=== 1. Tool Availability & Versions ==="
for cmd in gcc g++ gdb make cmake ninja pkg-config python3 node npm npx sqlite3 git gh; do
  if p="$(command -v "${cmd}" 2>/dev/null)"; then
    v="$("${cmd}" --version 2>&1 | head -n 1)"
    ok "${cmd} -> ${p} (${v})"
  else
    bad "${cmd} is NOT installed"
  fi
done
if command -v uv >/dev/null 2>&1; then
  ok "uv (optional upstream) -> $(command -v uv) ($(uv --version))"
else
  warn "uv not installed yet (optional — see docs/PYTHON_GUIDE.md)"
fi

echo ""
echo "=== 2. C / C++ Compilation, Standards & Debug Symbols ==="
if command -v gcc >/dev/null 2>&1 && command -v g++ >/dev/null 2>&1; then
  CC_DIR="${TMP_ROOT}/cc"
  mkdir -p "${CC_DIR}"
  printf '#include <stdio.h>\nint main(void){printf("C%%ld\\n",__STDC_VERSION__);return 0;}\n' > "${CC_DIR}/t.c"
  if gcc -std=c17 -Wall -Wextra -Werror -g "${CC_DIR}/t.c" -o "${CC_DIR}/tc17" && OUT="$("${CC_DIR}/tc17")" && [[ "${OUT}" == "C201710" ]]; then
    ok "C17 compile & run (${OUT})"
  else
    bad "C17 compile/run failed"
  fi

  printf '#include <iostream>\nint main(){std::cout<<__cplusplus<<"\\n";return 0;}\n' > "${CC_DIR}/t.cpp"
  for pair in "c++17:201703" "c++20:202002" "c++23:202302"; do
    std="${pair%%:*}"
    exp="${pair##*:}"
    if g++ -std="${std}" -Wall -Wextra -Werror -g "${CC_DIR}/t.cpp" -o "${CC_DIR}/t_${std}" && OUT="$("${CC_DIR}/t_${std}")" && [[ "${OUT}" == "${exp}" ]]; then
      ok "${std} compile & run (${OUT})"
    else
      bad "${std} compile/run failed"
    fi
  done

  if file "${CC_DIR}/t_c++20" 2>/dev/null | grep -qi 'with debug_info'; then
    ok "Debug symbols present (-g verified via file)"
  else
    warn "Could not confirm debug_info via file"
  fi
fi

echo ""
echo "=== 3. CMake + Ninja Isolated Build ==="
if command -v cmake >/dev/null 2>&1 && command -v ninja >/dev/null 2>&1; then
  CM_DIR="${TMP_ROOT}/cmake-test"
  cp -r /home/mahdi/Ubuntu-Setup/templates/cpp-cmake "${CM_DIR}"
  if cmake -S "${CM_DIR}" -B "${CM_DIR}/build-debug" -G Ninja -DCMAKE_BUILD_TYPE=Debug >/dev/null \
     && cmake --build "${CM_DIR}/build-debug" >/dev/null \
     && OUT="$("${CM_DIR}/build-debug/hk_cpp_app")" && [[ "${OUT}" == *"CMake + Ninja"* ]]; then
    ok "CMake + Ninja template build & run passed"
  else
    bad "CMake + Ninja build/run failed"
  fi
else
  bad "cmake or ninja missing — skipped CMake test"
fi

echo ""
echo "=== 4. Python Isolated Virtual Environment ==="
PY_DIR="${TMP_ROOT}/py-test"
mkdir -p "${PY_DIR}"
if python3 -m venv "${PY_DIR}/.venv" && [[ -x "${PY_DIR}/.venv/bin/python" ]]; then
  ok "python3 -m venv created isolated environment"
  # shellcheck disable=SC1091
  source "${PY_DIR}/.venv/bin/activate"
  VENV_PY="$(command -v python)"
  deactivate
  [[ "${VENV_PY}" == "${PY_DIR}/.venv/bin/python" ]] \
    && ok "venv activation points to isolated interpreter" \
    || bad "venv activation mismatch: ${VENV_PY}"
  "${PY_DIR}/.venv/bin/python" -m pip --version >/dev/null \
    && ok "pip available strictly inside .venv" \
    || bad "pip missing inside .venv"
else
  bad "python3 -m venv failed (is python3-venv installed?)"
fi

echo ""
echo "=== 5. Node.js, npm & npx Isolated Test ==="
if command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1; then
  JS_DIR="${TMP_ROOT}/js-test"
  mkdir -p "${JS_DIR}"
  if OUT="$(node -e 'console.log("node-ok")')" && [[ "${OUT}" == "node-ok" ]]; then
    ok "Node.js execution passed"
  else
    bad "Node.js execution failed"
  fi
  if (cd "${JS_DIR}" && npm init -y >/dev/null && [[ -f package.json ]]); then
    ok "npm local init passed (isolated temp dir)"
  else
    bad "npm local init failed"
  fi
  command -v npx >/dev/null 2>&1 && ok "npx available" || bad "npx missing"
else
  bad "node or npm missing — skipped Node.js test"
fi

echo ""
echo "=== 6. SQLite3 Isolated CRUD Test ==="
if command -v sqlite3 >/dev/null 2>&1; then
  DB="${TMP_ROOT}/test.db"
  if sqlite3 "${DB}" "CREATE TABLE items(id INTEGER PRIMARY KEY, name TEXT); INSERT INTO items(name) VALUES ('hellskitchen');" \
     && OUT="$(sqlite3 "${DB}" "SELECT name FROM items;")" && [[ "${OUT}" == "hellskitchen" ]]; then
    ok "SQLite3 CREATE/INSERT/SELECT passed"
  else
    bad "SQLite3 CRUD test failed"
  fi
else
  bad "sqlite3 missing — skipped SQLite3 test"
fi

echo ""
echo "=== 7. Project Scaffolder & Safety Test ==="
SCAFFOLD="/home/mahdi/Ubuntu-Setup/scripts/new-project.sh"
if [[ -x "${SCAFFOLD}" ]]; then
  if "${SCAFFOLD}" python "../escape" --dest "${TMP_ROOT}" >/dev/null 2>&1; then
    bad "new-project.sh failed to reject path traversal!"
  else
    ok "new-project.sh rejected path traversal '../escape'"
  fi
  if "${SCAFFOLD}" python "valid_test_proj" --dest "${TMP_ROOT}" --no-git >/dev/null \
     && [[ -f "${TMP_ROOT}/valid_test_proj/main.py" ]]; then
    ok "new-project.sh scaffolded valid_test_proj cleanly"
  else
    bad "new-project.sh failed to scaffold valid_test_proj"
  fi
else
  bad "new-project.sh missing or not executable"
fi

echo ""
echo "=== 8. Shell Accessibility (Bash & Zsh) & PATH Hygiene ==="
for sh_bin in bash zsh; do
  if command -v "${sh_bin}" >/dev/null 2>&1; then
    if "${sh_bin}" -c 'command -v gcc && command -v python3 && command -v git' >/dev/null; then
      ok "Core tools reachable from ${sh_bin}"
    else
      bad "Core tools missing in ${sh_bin}"
    fi
  fi
done
DUPES="$(tr ':' '\n' <<< "${PATH}" | sort | uniq -d)"
[[ -z "${DUPES}" ]] && ok "No duplicate PATH entries" || warn "Duplicate PATH entries: ${DUPES}"

echo ""
echo "SUMMARY: PASS=${PASS} FAIL=${FAIL} WARN=${WARN}"
[[ "${FAIL}" -eq 0 ]]
