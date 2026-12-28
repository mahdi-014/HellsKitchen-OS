# HellsKitchen OS — Modular Lightweight Zsh Configuration
# Sourced via a managed block in ~/.zshrc (never overwrites user config).
# Zero network calls, zero Oh My Zsh, zero heavy frameworks.

# --- 1. History (duplicate-free, shared, leading-space excluded) ---
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY
setopt EXTENDED_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# --- 2. Navigation & Quality-of-Life ---
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP

# --- 3. Fast Intelligent Tab Completion (Case-Insensitive) ---
autoload -Uz compinit
ZCOMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-${ZSH_VERSION}"
mkdir -p "${ZCOMPDUMP:h}"
# Full rebuild only when cache is missing or older than 24 hours.
if [[ -f "${ZCOMPDUMP}" && -z "$(find "${ZCOMPDUMP}" -mtime +0 2>/dev/null)" ]]; then
  compinit -C -d "${ZCOMPDUMP}"
else
  compinit -d "${ZCOMPDUMP}"
fi
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{#8E8E93}-- %d --%f'

# --- 4. Key Bindings (Emacs-style sane defaults + word jump) ---
bindkey -e
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[3~' delete-char
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# --- 5. Non-Destructive Productivity Aliases & Helpers ---
# Never override rm, sudo, cp, mv, or package managers.
alias ll='ls -alFh --color=auto'
alias la='ls -A --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias gs='git status -sb'
alias ga='git add'
alias gcmt='git commit'
alias gp='git push'
alias glg='git log --oneline --decorate --graph -n 20'
alias ports='ss -tulpn'

# Ubuntu installs bat as 'batcat'.
if ! command -v bat >/dev/null 2>&1 && command -v batcat >/dev/null 2>&1; then
  alias bat='batcat'
fi

mkcd() {
  if [[ -z "${1:-}" ]]; then
    echo "Usage: mkcd <directory>" >&2
    return 1
  fi
  mkdir -p -- "$1" && cd -- "$1"
}

# --- 6. CLI Tool Integrations (Local & Fast) ---
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

if command -v fzf >/dev/null 2>&1; then
  if [[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]]; then
    source /usr/share/doc/fzf/examples/key-bindings.zsh
  fi
  if [[ -f /usr/share/doc/fzf/examples/completion.zsh ]]; then
    source /usr/share/doc/fzf/examples/completion.zsh
  fi
  export FZF_DEFAULT_OPTS='--color=bg+:#2C2C2E,bg:#111113,spinner:#64A8FF,hl:#64A8FF,fg:#F5F5F7,header:#8E8E93,info:#B4BEFE,pointer:#64A8FF,marker:#76D7A4,fg+:#F5F5F7,prompt:#64A8FF,hl+:#B4BEFE'
fi

# --- 7. Starship Prompt ---
if command -v starship >/dev/null 2>&1; then
  export STARSHIP_CONFIG="${HOME}/.config/starship.toml"
  eval "$(starship init zsh)"
fi

# --- 8. Autosuggestions (Official Ubuntu Package Path) ---
if [[ -f /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#8E8E93'
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# --- 9. Syntax Highlighting — MUST BE LOADED LAST ---
if [[ -f /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
