#!/usr/bin/env bash
# HellsKitchen OS — Phase 11B: User-Level Terminal Configuration
# Configures: managed Zsh block, Starship prompt, Ptyxis Graphite palette +
# separate HellsKitchen Dev profile (preserves original profile, shortcuts, Bash,
# and login shell!). NEVER run as root/sudo.
set -euo pipefail

DRY_RUN=0
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1

if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] Previewing Phase 11B (Terminal Configuration) — no files or settings written."
fi

if [[ "${EUID}" -eq 0 ]]; then
  echo "ERROR: Do NOT run this script as root or with sudo." >&2
  exit 1
fi

REPO_ROOT="/home/mahdi/Ubuntu-Setup"
ZSH_CFG="${REPO_ROOT}/configs/zsh/hellskitchen.zsh"
STARSHIP_SRC="${REPO_ROOT}/configs/starship/starship.toml"
PALETTE_SRC="${REPO_ROOT}/configs/ptyxis/hellskitchen-graphite.palette"

ZSHRC="${HOME}/.zshrc"
STARSHIP_DEST="${HOME}/.config/starship.toml"
PALETTE_DIR="${HOME}/.local/share/org.gnome.Ptyxis/palettes"
PALETTE_DEST="${PALETTE_DIR}/hellskitchen-graphite.palette"

DEV_UUID="48656c6c734b69746368656e44657631"
DEV_PROFILE_SCHEMA="org.gnome.Ptyxis.Profile:/org/gnome/Ptyxis/Profiles/${DEV_UUID}/"

BLOCK_START="# >>> HellsKitchen OS Zsh >>>"
BLOCK_END="# <<< HellsKitchen OS Zsh <<<"

# Validate source config files first.
for f in "${ZSH_CFG}" "${STARSHIP_SRC}" "${PALETTE_SRC}"; do
  if [[ ! -f "${f}" ]]; then
    echo "ERROR: Missing config file: ${f}" >&2
    exit 1
  fi
done

if command -v zsh >/dev/null 2>&1; then
  zsh -n "${ZSH_CFG}"
  echo "[OK] Zsh syntax valid: ${ZSH_CFG}"
else
  echo "[INFO] zsh not installed yet — syntax check will run after 11-terminal-install.sh"
fi

if python3 -c "import tomllib, sys; tomllib.load(open(sys.argv[1],'rb'))" "${STARSHIP_SRC}" 2>/dev/null; then
  echo "[OK] Starship TOML valid: ${STARSHIP_SRC}"
fi

# Timestamped backup (never exposes file contents).
BACKUP_ROOT="${REPO_ROOT}/backups"
LATEST_PTR="${BACKUP_ROOT}/phase11-latest-backup.path"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="${BACKUP_ROOT}/phase11-terminal-${STAMP}"

SAVE_BACKUP=1
if [[ -f "${LATEST_PTR}" && -d "$(cat "${LATEST_PTR}")" ]]; then
  SAVE_BACKUP=0
  echo "INFO: Existing Phase 11 baseline backup preserved: $(cat "${LATEST_PTR}")"
fi

if [[ "${DRY_RUN}" -eq 0 && "${SAVE_BACKUP}" -eq 1 ]]; then
  mkdir -p "${BACKUP_DIR}"
  if [[ -f "${ZSHRC}" ]]; then
    cp -p "${ZSHRC}" "${BACKUP_DIR}/zshrc.orig"
    echo "backed_up" > "${BACKUP_DIR}/zshrc.existed"
  else
    echo "absent" > "${BACKUP_DIR}/zshrc.existed"
  fi
  if [[ -f "${STARSHIP_DEST}" ]]; then
    cp -p "${STARSHIP_DEST}" "${BACKUP_DIR}/starship.toml.orig"
    echo "backed_up" > "${BACKUP_DIR}/starship.existed"
  else
    echo "absent" > "${BACKUP_DIR}/starship.existed"
  fi
  if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
    {
      echo "font-name=$(dconf read /org/gnome/Ptyxis/font-name 2>/dev/null || true)"
      echo "use-system-font=$(dconf read /org/gnome/Ptyxis/use-system-font 2>/dev/null || true)"
      echo "interface-style=$(dconf read /org/gnome/Ptyxis/interface-style 2>/dev/null || true)"
      echo "default-profile-uuid=$(dconf read /org/gnome/Ptyxis/default-profile-uuid 2>/dev/null || true)"
      echo "profile-uuids=$(dconf read /org/gnome/Ptyxis/profile-uuids 2>/dev/null || true)"
    } > "${BACKUP_DIR}/ptyxis-baseline.env"
  fi
  echo "${BACKUP_DIR}" > "${LATEST_PTR}"
  echo "Backup created: ${BACKUP_DIR} (contents not printed)"
fi

echo "=== STEP 1: Managed Zsh Block in ~/.zshrc ==="
if [[ -f "${ZSHRC}" ]] && grep -qF "${BLOCK_START}" "${ZSHRC}"; then
  echo "OK (already configured): Managed Zsh block present in ${ZSHRC}"
else
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] APPEND managed block to ${ZSHRC} sourcing ${ZSH_CFG}"
  else
    {
      echo ""
      echo "${BLOCK_START}"
      echo "[[ -f \"${ZSH_CFG}\" ]] && source \"${ZSH_CFG}\""
      echo "${BLOCK_END}"
    } >> "${ZSHRC}"
    echo "APPLIED: Added managed block to ${ZSHRC} (existing content preserved)"
  fi
fi

if [[ "${DRY_RUN}" -eq 0 ]] && command -v zsh >/dev/null 2>&1; then
  zsh -n "${ZSHRC}"
  echo "[OK] Zsh syntax valid: ${ZSHRC}"
fi

echo "=== STEP 2: Starship Prompt Configuration ==="
if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] INSTALL: ${STARSHIP_SRC} -> ${STARSHIP_DEST}"
else
  mkdir -p "${HOME}/.config"
  cp "${STARSHIP_SRC}" "${STARSHIP_DEST}"
  echo "APPLIED: Installed ${STARSHIP_DEST}"
fi

echo "=== STEP 3: Ptyxis Graphite Palette ==="
if [[ "${DRY_RUN}" -eq 1 ]]; then
  echo "[DRY-RUN] INSTALL: ${PALETTE_SRC} -> ${PALETTE_DEST}"
else
  mkdir -p "${PALETTE_DIR}"
  cp "${PALETTE_SRC}" "${PALETTE_DEST}"
  echo "APPLIED: Installed ${PALETTE_DEST}"
fi

echo "=== STEP 4: Ptyxis Developer Profile (Preserves Original Profile & Shortcuts) ==="
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
  echo "INFO: DBUS_SESSION_BUS_ADDRESS unset — skipping live Ptyxis GSettings."
  echo "      Run inside your active GNOME session to apply Ptyxis profile settings."
else
  CUR_PROFILES="$(gsettings get org.gnome.Ptyxis profile-uuids)"
  NEW_PROFILES="$(python3 - "${CUR_PROFILES}" "${DEV_UUID}" <<'PY'
import ast, sys
raw, u = sys.argv[1].strip(), sys.argv[2]
items = [] if raw.startswith("@as") else [str(x) for x in ast.literal_eval(raw)]
if u not in items:
    items.append(u)
print("[" + ", ".join(repr(x) for x in items) + "]")
PY
)"
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[DRY-RUN] SET Ptyxis font-name='JetBrains Mono 12', use-system-font=false, interface-style='dark'"
    echo "[DRY-RUN] ADD profile UUID ${DEV_UUID} -> profiles ${NEW_PROFILES} (keeps original profile & shortcuts!)"
    echo "[DRY-RUN] SET profile label='HellsKitchen Dev', palette='HellsKitchen Graphite', opacity=1.0, cell-height-scale=1.12"
  else
    gsettings set org.gnome.Ptyxis font-name "'JetBrains Mono 12'"
    gsettings set org.gnome.Ptyxis use-system-font false
    gsettings set org.gnome.Ptyxis interface-style "'dark'"
    gsettings set org.gnome.Ptyxis profile-uuids "${NEW_PROFILES}"
    gsettings set "${DEV_PROFILE_SCHEMA}" label "'HellsKitchen Dev'"
    gsettings set "${DEV_PROFILE_SCHEMA}" palette "'HellsKitchen Graphite'"
    gsettings set "${DEV_PROFILE_SCHEMA}" opacity 1.0
    gsettings set "${DEV_PROFILE_SCHEMA}" cell-height-scale 1.12
    gsettings set "${DEV_PROFILE_SCHEMA}" scrollback-lines 10000
    gsettings set "${DEV_PROFILE_SCHEMA}" preserve-directory "'safe'"
    if command -v zsh >/dev/null 2>&1; then
      ZSH_BIN="$(command -v zsh)"
      gsettings set "${DEV_PROFILE_SCHEMA}" use-custom-command true
      gsettings set "${DEV_PROFILE_SCHEMA}" custom-command "'${ZSH_BIN}'"
    fi
    gsettings set org.gnome.Ptyxis default-profile-uuid "'${DEV_UUID}'"
    echo "APPLIED: HellsKitchen Dev profile active (original profile & Ctrl+C/V/A shortcuts untouched)"
  fi
fi

echo ""
echo "NOTE: Login shell (\$SHELL) was NOT changed automatically; Bash remains intact."
echo "After testing Zsh interactively ('zsh'), you may OPTIONALLY change default shell later:"
echo "  chsh -s \"\$(command -v zsh)\""
echo "Next: Run /home/mahdi/Ubuntu-Setup/scripts/11-terminal-verify.sh"
