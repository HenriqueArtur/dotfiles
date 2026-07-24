#!/usr/bin/env bash
# Install dotfiles on macOS or Linux. Idempotent.
#
# Usage:
#   ./install.sh           # refuse to overwrite existing non-symlink files
#   ./install.sh --force   # back existing files up as <file>.pre-dotfiles.bak,
#                          # then symlink. Used by automated provisioning where
#                          # the OS ships default dotfiles (e.g. /etc/skel/.zshrc).

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FORCE=0

for arg in "$@"; do
  case "$arg" in
    -f|--force) FORCE=1 ;;
    -h|--help)
      sed -n '2,10p' "${BASH_SOURCE[0]}"
      exit 0
      ;;
    *)
      echo "[dotfiles] unknown argument: $arg" >&2
      exit 2
      ;;
  esac
done

detect_os() {
  case "$(uname -s)" in
    Darwin) echo "macos" ;;
    Linux)  echo "linux" ;;
    *)
      echo "[dotfiles] Unsupported OS: $(uname -s)" >&2
      exit 1
      ;;
  esac
}

# Symlink every file inside $src_dir into $HOME, preserving the relative path.
# Refuses to overwrite existing non-symlink files. Skips itself if the symlink
# already points to the right place.
apply_layer() {
  local src_dir="$1"
  local label="$2"

  if [ ! -d "$src_dir" ]; then
    return 0
  fi

  # Find every file (not directory) under src_dir.
  local file rel dest dest_parent
  while IFS= read -r -d '' file; do
    rel="${file#"$src_dir"/}"
    dest="$HOME/$rel"
    dest_parent="$(dirname "$dest")"

    mkdir -p "$dest_parent"

    if [ -L "$dest" ]; then
      local current
      current="$(readlink "$dest")"
      if [ "$current" = "$file" ]; then
        echo "[dotfiles/$label] ok  $rel"
        continue
      fi
      echo "[dotfiles/$label] ERR $rel — symlink points to $current, refusing to overwrite" >&2
      exit 1
    fi

    if [ -e "$dest" ]; then
      if [ "$FORCE" -eq 1 ]; then
        local backup="${dest}.pre-dotfiles.bak"
        if [ -e "$backup" ]; then
          # Second run with --force: original was already backed up. Remove the
          # current file (which is either an OS-shipped default or a stale copy)
          # and re-link. The backup stays as the historical record.
          rm -f "$dest"
        else
          mv "$dest" "$backup"
          echo "[dotfiles/$label] bak $rel -> $(basename "$backup")"
        fi
      else
        echo "[dotfiles/$label] ERR $rel — file exists and is not a symlink, refusing to overwrite" >&2
        echo "                      back it up manually, or re-run with --force" >&2
        exit 1
      fi
    fi

    ln -s "$file" "$dest"
    echo "[dotfiles/$label] +   $rel"
  done < <(find "$src_dir" -type f -print0)
}

# Refuse if the same relative path exists in both common/ and the OS folder.
# Otherwise a later layer would silently take precedence.
check_conflicts() {
  local os="$1"
  local common="$REPO_DIR/common"
  local os_dir="$REPO_DIR/$os"

  if [ ! -d "$common" ] || [ ! -d "$os_dir" ]; then
    return 0
  fi

  local file rel counterpart
  while IFS= read -r -d '' file; do
    rel="${file#"$common"/}"
    counterpart="$os_dir/$rel"
    if [ -e "$counterpart" ]; then
      echo "[dotfiles] ERR conflict: $rel exists in both common/ and $os/" >&2
      exit 1
    fi
  done < <(find "$common" -type f -print0)
}

main() {
  local os
  os="$(detect_os)"
  echo "[dotfiles] OS detected: $os"

  check_conflicts "$os"

  apply_layer "$REPO_DIR/common" "common"
  apply_layer "$REPO_DIR/$os"    "$os"

  echo "[dotfiles] done."
}

main "$@"
