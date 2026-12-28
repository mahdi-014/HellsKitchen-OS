#!/usr/bin/env bash
# HellsKitchen OS Recovery Module — Terminal (Ptyxis + Zsh + Starship; Bash stays login shell!)
# Zero hardcoded paths. Checks project-managed templates without clobbering existing dotfiles.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
DO_APPLY=0
[[ "${1:-}" == "--apply" ]] && DO_APPLY=1

echo "[terminal] Mode: $([[ "${DO_APPLY}" -eq 1 ]] && echo 'APPLY' || echo 'DRY-RUN')"
echo "[terminal] Current login shell preserved: ${SHELL:-unknown} (Bash remains system default)"

for pkg in zsh zsh-autosuggestions zsh-syntax-highlighting starship zoxide fzf ripgrep bat btop; do
  if dpkg-query -W -f='${Status}\n' "${pkg}" 2>/dev/null | grep -q 'install ok installed'; then
    echo "  [OK] package installed: ${pkg}"
  else
    echo "  [MISSING] package: ${pkg} (install via sudo apt install ${pkg})"
  fi
done

# Resolve both original repo layout AND extracted portable archive layout cleanly!
PALETTE=""
for p in \
  "${REPO_ROOT}/configs/ptyxis/hellskitchen-graphite.palette" \
  "${REPO_ROOT}/configs/ptyxis-palettes/hellskitchen-graphite.palette"; do
  [[ -f "${p}" ]] && PALETTE="${p}" && break
done

STARSHIP_SRC=""
for p in \
  "${REPO_ROOT}/configs/starship/starship.toml" \
  "${REPO_ROOT}/configs/starship.toml"; do
  [[ -f "${p}" ]] && STARSHIP_SRC="${p}" && break
done

ZSH_SRC=""
for p in \
  "${REPO_ROOT}/configs/zsh/hellskitchen.zsh" \
  "${REPO_ROOT}/configs/hellskitchen.zsh"; do
  [[ -f "${p}" ]] && ZSH_SRC="${p}" && break
done

for f in "${PALETTE}" "${STARSHIP_SRC}" "${ZSH_SRC}"; do
  if [[ -n "${f}" && -f "${f}" ]]; then
    echo "  [OK] template present: ${f#${REPO_ROOT}/}"
  fi
done
[[ -z "${PALETTE}" ]]      && echo "  [INFO] palette template absent"
[[ -z "${STARSHIP_SRC}" ]] && echo "  [INFO] starship template absent"
[[ -z "${ZSH_SRC}" ]]      && echo "  [INFO] zsh template absent"

if [[ "${DO_APPLY}" -eq 0 ]]; then
  echo "  [DRY-RUN] Would deploy missing managed config templates to ${HOME}/.config/ without overwriting existing user edits."
  exit 0
fi

# Deploy non-destructively (never overwrite existing user files without backup!)
mkdir -p "${HOME}/.config" "${HOME}/.local/share/org.gnome.Ptyxis/palettes"
[[ -n "${PALETTE}" && -f "${PALETTE}" && ! -f "${HOME}/.local/share/org.gnome.Ptyxis/palettes/$(basename "${PALETTE}")" ]] && \
  cp -p "${PALETTE}" "${HOME}/.local/share/org.gnome.Ptyxis/palettes/" && echo "  [APPLIED] Installed Ptyxis palette"
[[ -n "${STARSHIP_SRC}" && -f "${STARSHIP_SRC}" && ! -f "${HOME}/.config/starship.toml" ]] && \
  cp -p "${STARSHIP_SRC}" "${HOME}/.config/starship.toml" && echo "  [APPLIED] Installed starship.toml"
[[ -n "${ZSH_SRC}" && -f "${ZSH_SRC}" && ! -f "${HOME}/.config/hellskitchen/hellskitchen.zsh" ]] && \
  mkdir -p "${HOME}/.config/hellskitchen" && cp -p "${ZSH_SRC}" "${HOME}/.config/hellskitchen/hellskitchen.zsh" && \
  echo "  [APPLIED] Installed hellskitchen.zsh (source manually from ~/.zshrc)"
echo "[terminal] Complete. Bash login shell untouched."
