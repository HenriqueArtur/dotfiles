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

## Notes

- Files are symlinked, not copied. Edit them in-place and commit from the repo.
- `common/` wins nothing — if a filename exists in both `common/` and the OS folder, the installer errors so you catch the conflict early.
