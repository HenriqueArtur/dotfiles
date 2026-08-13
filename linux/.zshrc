# ~/.zshrc — interactive Linux shell (Lima VMs, servers).
#
# Only interactive-shell concerns live here: prompt, aliases, history,
# tool activation with completions. PATH and always-on envs live in
# .zshenv so non-interactive callers (`limactl shell <vm> <cmd>`, cron,
# CI hooks) see them too.

# Powerlevel10k instant prompt. Repaints the cached prompt before the rest of
# this file runs, so shell startup feels instant. It must stay at the very top
# and nothing above it may write to stdout/stderr, or p10k prints a warning.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY

# Basic zsh niceties
setopt AUTO_CD INTERACTIVE_COMMENTS

# zsh-autocomplete (marlonrichert/zsh-autocomplete). Must be sourced BEFORE
# `compinit` — it calls its own compinit with the flags it needs. Absence is
# tolerated so plain servers without the clone still get a working shell.
if [[ -r "$HOME/repos/zsh-autocomplete/zsh-autocomplete.plugin.zsh" ]]; then
  # autocomplete binds keys to widgets (menu-search, recent-paths) that it
  # only defines lazily. syntax-highlighting scans every binding at load and
  # warns loudly about the "missing" widgets. Pre-declaring them as no-op
  # user widgets silences the warnings without changing behaviour — the
  # real definitions from autocomplete override these at first use.
  zle -N menu-search
  zle -N recent-paths
  # chpwd_recent_dirs (used by autocomplete's recent-paths widget) writes to
  # a state dir that zsh does not create on its own. Missing dir => noisy
  # `no such file or directory` on every `cd`.
  [[ -d "$HOME/.local/share/zsh" ]] || mkdir -p "$HOME/.local/share/zsh"
  source "$HOME/repos/zsh-autocomplete/zsh-autocomplete.plugin.zsh"
else
  autoload -Uz compinit && compinit -i
fi

# Prompt: powerlevel10k, driven by ~/.p10k.zsh from the common/ layer — the
# same config this repo installs on macOS, so both look identical.
#
# The theme itself is not a dotfile; it is cloned per machine (devbox's
# provision.sh puts it in ~/repos/powerlevel10k). When it is absent — a plain
# server, or a VM provisioned before p10k was added — fall back to the minimal
# path + git-branch prompt instead of leaving the shell promptless.
_p10k_theme=""
for _candidate in \
  "$HOME/repos/powerlevel10k/powerlevel10k.zsh-theme" \
  "$HOME/powerlevel10k/powerlevel10k.zsh-theme" \
  "/usr/share/powerlevel10k/powerlevel10k.zsh-theme"; do
  if [[ -r "$_candidate" ]]; then
    _p10k_theme="$_candidate"
    break
  fi
done

if [[ -n "$_p10k_theme" ]]; then
  source "$_p10k_theme"
  [[ -r "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"
else
  autoload -Uz vcs_info
  precmd() { vcs_info }
  zstyle ':vcs_info:git:*' formats ' (%b)'
  setopt PROMPT_SUBST
  PROMPT='%F{cyan}%~%f%F{yellow}${vcs_info_msg_0_}%f %# '
fi
unset _p10k_theme _candidate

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

# mise: hooks + completions (PATH already exported in .zshenv).
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# Rust: sourcing .cargo/env is a no-op for PATH here (already in .zshenv)
# but preserves other cargo-defined env for interactive use.
if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi

# Land in the projects mount on every new interactive shell so `limactl
# shell <vm>` drops the user straight into their code.
#
# `limactl shell` tries to mirror the Mac's CWD inside the VM. When the
# Mac path does not exist in the guest (e.g. running from ~/Documents/dev
# on macOS, which is not a real path inside the VM), Lima leaves the
# shell in a broken PWD and prints "no such file or directory" errors
# from any downstream `cd` hook. We treat "broken PWD" and "home" as
# equivalent invitations to jump to ~/projects.
if [ -d "$HOME/projects" ]; then
  if [ ! -d "$PWD" ] || [ "$PWD" = "$HOME" ]; then
    cd "$HOME/projects" || true
  fi
fi

# zsh-autosuggestions + zsh-syntax-highlighting — Mac parity for interactive
# shells. Both installed by the devbox provisioner via apt. Sources the apt
# paths on Ubuntu; silently no-ops on systems without them. Syntax highlighting
# hooks ZLE and must be the LAST plugin sourced (its own docs insist on it).
[[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
