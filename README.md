# dotfiles

Cross-platform dotfiles. Detects the OS and applies only what makes sense for it.

## Layout

```
dotfiles/
├── install.sh       # detects OS, symlinks the right files
├── common/          # applied on every OS (.gitconfig, etc.)
├── linux/           # Linux-only (.zshrc for Lima VM / servers)
└── macos/           # macOS-only (empty for now; fill when needed)
```

The installer is idempotent — safe to re-run whenever you change something.

## Install

```bash
git clone <this-repo> ~/Documents/dev/dotfiles
cd ~/Documents/dev/dotfiles
./install.sh
```

It will:

1. Detect whether you're on macOS or Linux.
2. Symlink files from `common/` into `$HOME`.
3. Symlink files from the matching OS folder into `$HOME`.
4. Refuse to overwrite existing files that aren't already the right symlink.

## Adding a new dotfile

1. Drop the file into `common/`, `linux/`, or `macos/`, keeping the same relative path it would have under `$HOME`.
2. Re-run `./install.sh`.

Example: to add `~/.config/foo/bar.conf` for Linux only, create it at `linux/.config/foo/bar.conf`.

## Prompt: powerlevel10k

`common/.p10k.zsh` is the shared prompt config — the same file on macOS and in
every Lima VM, so the prompt looks identical everywhere. `linux/.zshrc` sources
the theme from the first of these that exists:

```
~/repos/powerlevel10k/powerlevel10k.zsh-theme     # devbox VMs (cloned by provision.sh)
~/powerlevel10k/powerlevel10k.zsh-theme
/usr/share/powerlevel10k/powerlevel10k.zsh-theme
```

The theme is a git clone, not a dotfile, so it is not in this repo. Install it
on a machine that lacks it with:

```bash
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/repos/powerlevel10k
```

Without it, `.zshrc` falls back to a minimal path + git-branch prompt, so a bare
server still gets a working shell. Rendering the icons needs a Nerd Font in the
*terminal* (config is `nerdfont-complete`), which is a host-side setting — over
`limactl shell` the Mac's terminal font is what matters.

Re-run `p10k configure` to change the prompt; it rewrites `~/.p10k.zsh`, which
is a symlink into this repo, so commit the diff afterwards.

## Notes

- Files are symlinked, not copied. Edit them in-place and commit from the repo.
- `common/` wins nothing — if a filename exists in both `common/` and the OS folder, the installer errors so you catch the conflict early.
- On a Mac that already has a real `~/.p10k.zsh`, the first `./install.sh` will
  refuse to replace it. Re-run with `--force` to back it up as
  `~/.p10k.zsh.pre-dotfiles.bak` and symlink the repo copy instead.
