#!/usr/bin/env bash
# HellsKitchen OS — Phase 14: Antigravity Standalone IDE Launcher Fix
# Performs runtime discovery inside ~/.local/opt/antigravity-ide/ (zero guessing!),
# creates validated user-level ~/.local/share/applications/antigravity-ide.desktop,
# preserves existing /opt/Antigravity/ Antigravity App untouched.
# NO sudo, NO downloads, NO --no-sandbox, NO system-wide changes.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Previewing Antigravity Standalone IDE launcher fix — no files written."
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

IDE_DIR="${HOME}/.local/opt/antigravity-ide"
APP_DIR="${HOME}/.local/share/applications"
DESKTOP_FILE="${APP_DIR}/antigravity-ide.desktop"
BACKUP_DIR="/home/mahdi/Ubuntu-Setup/backups"

if [[ ! -d "${IDE_DIR}" ]]; then
  echo "ERROR: Extracted IDE directory not found: ${IDE_DIR}" >&2
  exit 1
fi

echo "=== 1. Inspecting Extracted IDE Directory ==="
echo "Directory: ${IDE_DIR}"
ls -la "${IDE_DIR}" | head -n 30

# Discover bundled .desktop template, product metadata, executable, and icon via Python.
DISCOVERY="$(python3 - "${IDE_DIR}" <<'PY'
import json, os, stat, sys

root = os.path.realpath(sys.argv[1])
exclude_names = {
    "chrome-sandbox", "chrome_crashpad_handler", "libffmpeg.so",
    "xdg-open", "xdg-settings", "rg", "crashpad_handler",
}
exclude_exts = {".so", ".pak", ".bin", ".dat", ".json", ".txt", ".md", ".html", ".css", ".js", ".asar", ".node", ".png", ".svg", ".ico", ".yml", ".yaml", ".xml", ".sh"}

# 1. Inspect metadata
wm_class = ""
comment = "Antigravity Standalone IDE"
for meta_rel in (
    "resources/app/product.json",
    "resources/app/package.json",
):
    mp = os.path.join(root, meta_rel)
    if os.path.isfile(mp):
        try:
            d = json.load(open(mp, encoding="utf-8", errors="ignore"))
            print(f"META={meta_rel} name={d.get('nameShort') or d.get('name','')} version={d.get('version','')}", file=sys.stderr)
            if not wm_class and d.get("linuxIconName"):
                pass
            if not wm_class and d.get("applicationName"):
                wm_class = str(d.get("applicationName"))
            if not wm_class and d.get("nameShort"):
                wm_class = str(d.get("nameShort"))
            if d.get("description"):
                comment = str(d.get("description"))
        except Exception:
            pass

# 2. Check bundled .desktop templates
desktop_tpl = ""
for dp, _, files in os.walk(root):
    if dp[len(root):].count(os.sep) > 3:
        continue
    for f in files:
        if f.endswith(".desktop"):
            desktop_tpl = os.path.join(dp, f)
            print(f"TPL={desktop_tpl}", file=sys.stderr)
            break
    if desktop_tpl:
        break

# 3. Discover main executable (prefer exact IDE/app names at depth <= 2)
preferred_rel = [
    "antigravity-ide",
    "antigravity",
    "Antigravity",
    "bin/antigravity-ide",
    "bin/antigravity",
]
exe_found = ""
def is_exec_candidate(path):
    if not os.path.isfile(path):
        return False
    base = os.path.basename(path)
    if base in exclude_names or ".so." in base:
        return False
    _, ext = os.path.splitext(base)
    if ext.lower() in exclude_exts:
        return False
    st = os.stat(path)
    if not (st.st_mode & stat.S_IXUSR):
        return False
    return True

def is_elf_or_script(path):
    try:
        with open(path, "rb") as fh:
            magic = fh.read(4)
        return magic == b"\x7fELF" or magic.startswith(b"#!")
    except Exception:
        return False

for rel in preferred_rel:
    p = os.path.join(root, rel)
    if is_exec_candidate(p) and is_elf_or_script(p):
        exe_found = p
        break

if not exe_found:
    candidates = []
    for dp, dirs, files in os.walk(root):
        depth = dp[len(root):].count(os.sep)
        if depth > 2:
            dirs[:] = []
            continue
        for f in files:
            p = os.path.join(dp, f)
            if is_exec_candidate(p) and is_elf_or_script(p):
                score = 0
                fl = f.lower()
                if "antigravity" in fl: score += 10
                if "ide" in fl: score += 5
                if depth == 0: score += 3
                if os.path.basename(dp) == "bin": score += 2
                candidates.append((score, os.path.getsize(p), p))
    if candidates:
        candidates.sort(key=lambda x: (x[0], x[1]), reverse=True)
        exe_found = candidates[0][2]

# 4. Discover application icon (prefer linux icon png/svg)
icon_found = ""
icon_candidates = []
for dp, dirs, files in os.walk(root):
    depth = dp[len(root):].count(os.sep)
    if depth > 5:
        dirs[:] = []
        continue
    for f in files:
        fl = f.lower()
        if not (fl.endswith(".png") or fl.endswith(".svg")):
            continue
        p = os.path.join(dp, f)
        pl = p.lower()
        score = 0
        if "antigravity" in fl: score += 20
        if "code.png" in fl or "icon" in fl: score += 12
        if "linux" in pl: score += 8
        if "resources/app/resources" in pl: score += 10
        if fl.endswith(".svg"): score += 3
        if "512" in fl or "256" in fl: score += 4
        if "node_modules" in pl or "extensions/" in pl: score -= 20
        if score > 0:
            icon_candidates.append((score, os.path.getsize(p), p))

if icon_candidates:
    icon_candidates.sort(key=lambda x: (x[0], x[1]), reverse=True)
    icon_found = icon_candidates[0][2]

print(f"EXE={exe_found}")
print(f"ICON={icon_found}")
print(f"WMCLASS={wm_class}")
print(f"COMMENT={comment}")
PY
)"

EXE_PATH="$(echo "${DISCOVERY}" | sed -n 's/^EXE=//p' | head -n1)"
ICON_PATH="$(echo "${DISCOVERY}" | sed -n 's/^ICON=//p' | head -n1)"
WM_CLASS="$(echo "${DISCOVERY}" | sed -n 's/^WMCLASS=//p' | head -n1)"
COMMENT_TEXT="$(echo "${DISCOVERY}" | sed -n 's/^COMMENT=//p' | head -n1)"

echo ""
echo "=== 2. Discovered Paths & Validation ==="
echo "Executable : ${EXE_PATH:-<NOT FOUND>}"
echo "Icon       : ${ICON_PATH:-<NOT FOUND>}"
echo "WMClass    : ${WM_CLASS:-<none>}"

if [[ -z "${EXE_PATH}" || ! -f "${EXE_PATH}" ]]; then
  echo "ERROR: Could not locate a runnable main IDE executable inside ${IDE_DIR}." >&2
  echo "Top-level executables:" >&2
  find "${IDE_DIR}" -maxdepth 2 -type f -executable 2>/dev/null || true
  exit 1
fi

if [[ ! -x "${EXE_PATH}" ]]; then
  echo "ERROR: Discovered executable lacks +x permission: ${EXE_PATH}" >&2
  exit 1
fi

# Reject wrong binary (never accidentally point to existing Antigravity App).
if [[ "${EXE_PATH}" == /opt/Antigravity* ]]; then
  echo "ERROR: Discovered path points to existing /opt/Antigravity App! Aborting." >&2
  exit 1
fi

# Quote Exec path safely per Desktop Entry spec if it contains spaces.
if [[ "${EXE_PATH}" == *" "* ]]; then
  EXEC_LINE="\"${EXE_PATH}\" %F"
else
  EXEC_LINE="${EXE_PATH} %F"
fi

ICON_LINE="${ICON_PATH:-applications-development}"
if [[ -z "${ICON_PATH}" ]]; then
  echo "WARN: No bundled icon found; falling back to 'applications-development'."
fi

DESKTOP_CONTENT="$(cat <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Antigravity IDE
GenericName=Integrated Development Environment
Comment=${COMMENT_TEXT:-Antigravity Standalone IDE}
Exec=${EXEC_LINE}
Icon=${ICON_LINE}
Terminal=false
Categories=Development;IDE;
StartupNotify=true
EOF
)"
if [[ -n "${WM_CLASS}" ]]; then
  DESKTOP_CONTENT+=$'\n'"StartupWMClass=${WM_CLASS}"
fi

echo ""
echo "=== 3. Desktop Launcher Preview (${DESKTOP_FILE}) ==="
echo "${DESKTOP_CONTENT}"

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo ""
  echo "[DRY-RUN] Would back up any existing ${DESKTOP_FILE}, write new entry, validate with desktop-file-validate, and run update-desktop-database."
  exit 0
fi

# Backup previous desktop entry if one exists (never overwrite prior backups).
if [[ -f "${DESKTOP_FILE}" ]]; then
  mkdir -p "${BACKUP_DIR}"
  BAK="${BACKUP_DIR}/antigravity-ide.desktop.$(date +%Y%m%d-%H%M%S).bak"
  cp -p "${DESKTOP_FILE}" "${BAK}"
  echo "Backed up existing desktop entry: ${BAK}"
fi

mkdir -p "${APP_DIR}"
printf '%s\n' "${DESKTOP_CONTENT}" > "${DESKTOP_FILE}"
chmod 644 "${DESKTOP_FILE}"

if command -v desktop-file-validate >/dev/null 2>&1; then
  desktop-file-validate "${DESKTOP_FILE}"
  echo "[PASS] desktop-file-validate passed: ${DESKTOP_FILE}"
else
  echo "WARN: desktop-file-validate not installed — skipped schema validation."
fi

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "${APP_DIR}"
  echo "[PASS] Refreshed user application database: ${APP_DIR}"
fi

echo ""
echo "Existing Antigravity App (/opt/Antigravity/antigravity-app) preserved untouched."
echo "Next steps (NO sudo):"
echo "  1) /home/mahdi/Ubuntu-Setup/scripts/14-ai-shortcuts.sh"
echo "  2) /home/mahdi/Ubuntu-Setup/scripts/14-ai-dock.sh"
echo "  3) /home/mahdi/Ubuntu-Setup/scripts/14-ai-verify.sh"
