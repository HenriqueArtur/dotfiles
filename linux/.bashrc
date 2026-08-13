# ~/.bashrc — interactive bash on Linux (Lima VMs, servers).
#
# Why this exists when we already have .zshrc: `limactl shell <vm>` starts
# bash inside the guest even when the user's login shell is zsh, so anything
# a user relies on interactively (PATH, `cd ~/projects`) has to be available
# in bash too. Kept intentionally minimal — the zsh side is the "real" one.

# If not interactive, bail early. Nothing below wants to run for scp/rsync/
# non-interactive automation.
case $- in
  *i*) ;;
  *) return ;;
esac

# `limactl shell <vm>` invokes /bin/bash regardless of the user's login
# shell (chsh has no effect on it). Everything else — plugins, p10k,
# autocomplete — lives in .zshrc, so hand control to zsh right away when
# it is available. Set DEVBOX_BASH_STAY=1 before `limactl shell` if you
# ever need to debug something in bash itself.
if [ -z "${DEVBOX_BASH_STAY:-}" ] && [ -x /usr/bin/zsh ]; then
  export SHELL=/usr/bin/zsh
  exec /usr/bin/zsh -l
fi

# --- Fallback bash config (hosts without zsh, or DEVBOX_BASH_STAY=1) --------

# History
HISTSIZE=50000
HISTFILESIZE=50000
HISTCONTROL=ignoredups:ignorespace
shopt -s histappend checkwinsize

# PATH: mise shims + local bins + cargo. Kept in sync with .zshenv on
# purpose — both interactive shells must see the same tools.
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$HOME/.cargo/bin:$PATH"

# Editor
export EDITOR="nvim"
export VISUAL="nvim"

# Colors
export CLICOLOR=1
alias ls='ls --color=auto'
alias ll='ls -lah'
alias la='ls -A'
alias grep='grep --color=auto'
alias v='nvim'
alias g='git'
alias gs='git status --short --branch'
alias lg='lazygit'

# Prompt: cwd + git branch when available. Simpler than the zsh one because
# bash is a fallback here, not the shell you spend the day in.
__git_branch() {
  git symbolic-ref --short HEAD 2>/dev/null | sed 's/^/ (/;s/$/)/'
}
PS1='\[\e[36m\]\w\[\e[33m\]$(__git_branch)\[\e[0m\] \$ '

# mise: hook so the prompt reacts to project versions.
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi

# Rust env (mostly a no-op for PATH here — already exported above).
if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi

# Land in ~/projects on shell startup so `limactl shell <vm>` drops the
# user into their code. Guarded the same way as the zsh version: also
# fires when PWD is a Mac path that does not exist in the guest.
if [ -d "$HOME/projects" ]; then
  if [ ! -d "$PWD" ] || [ "$PWD" = "$HOME" ]; then
    cd "$HOME/projects" || true
  fi
fi
