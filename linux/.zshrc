# ~/.zshrc — Linux (Lima VM, servers)

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY

# Basic zsh niceties
setopt AUTO_CD INTERACTIVE_COMMENTS
autoload -Uz compinit && compinit -i

# Prompt: minimal, shows path + git branch if any
autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats ' (%b)'
setopt PROMPT_SUBST
PROMPT='%F{cyan}%~%f%F{yellow}${vcs_info_msg_0_}%f %# '

# PATH
# `mise` shims live under ~/.local/share/mise/shims and expose global tools
# (npm-installed CLIs like `claude`, `pnpm`, etc). They are NOT added by
# `mise activate` — that only handles project-local versions — so we put
# the shims dir on PATH explicitly.
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$HOME/.cargo/bin:$PATH"

# Editor
export EDITOR="nvim"
export VISUAL="nvim"

# Colors
export CLICOLOR=1
export LS_COLORS='di=34:ln=35:so=32:pi=33:ex=31:bd=46;34:cd=43;34'

# Aliases
alias ls='ls --color=auto'
alias ll='ls -lah'
alias la='ls -A'
alias grep='grep --color=auto'
alias v='nvim'
alias g='git'
alias gs='git status --short --branch'
alias lg='lazygit'

# mise (runtime version manager)
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# Rust
if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi
