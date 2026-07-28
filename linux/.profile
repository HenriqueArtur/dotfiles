# ~/.profile — read by bash on login (and by sh always). Sources ~/.bashrc
# so `limactl shell <vm>` (which runs bash as a login shell) picks up PATH,
# aliases, and the ~/projects landing hook.

# PATH here too so non-interactive bash callers (sftp, non-interactive ssh)
# still see mise shims. Duplicating one line is worth avoiding a whole class
# of "why doesn't this see claude" bugs.
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$HOME/.cargo/bin:$PATH"

# Source .bashrc when running under bash. Ubuntu ships this by default; we
# reproduce it explicitly so we own the behaviour.
if [ -n "$BASH_VERSION" ] && [ -f "$HOME/.bashrc" ]; then
  . "$HOME/.bashrc"
fi
