# ~/.zshenv — sourced by every zsh invocation (interactive or not, login or
# not). Only put things here that MUST be available to non-interactive
# shells: PATH, XDG dirs, envs. Prompt, aliases, tool activation belong in
# ~/.zshrc.
#
# Motivation: `limactl shell <vm> <cmd>` and other non-interactive shell
# entrypoints do NOT read .zshrc. Without PATH here, mise-shim binaries
# like `claude` are invisible to those callers.

# ~/.local/bin: pip/cargo/manual installs.
# ~/.local/share/mise/shims: mise-installed CLIs (node, claude, etc).
#   `mise activate` in .zshrc handles PROJECT-scoped tool versions, but the
#   shims dir must be on PATH for global tools to be found in any shell.
# ~/.cargo/bin: rustup/cargo-installed tools (ai-jail, ai-memory, ...).
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$HOME/.cargo/bin:$PATH"

# Editor. Kept here so scripts and cron-like tools that inherit our env pick
# it up; the interactive shell will just re-export the same value.
export EDITOR="nvim"
export VISUAL="nvim"
