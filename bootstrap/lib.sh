#!/usr/bin/env bash
# Shared helpers for bootstrap scripts. Source it; don't run it.

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_SUFFIX=".pre-dotfiles.$(date +%Y%m%d%H%M%S)"

# link_path <repo-relative source> <absolute destination>
# Symlinks dest → source. An existing non-link file is moved aside, never deleted.
link_path() {
  local src="$DOTFILES_DIR/$1" dest="$2"
  if [ ! -e "$src" ]; then
    echo "missing in repo: $1" >&2
    return 1
  fi
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok       $dest"
    return 0
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest$BACKUP_SUFFIX"
    echo "backup   $dest → $dest$BACKUP_SUFFIX"
  fi
  ln -s "$src" "$dest"
  echo "linked   $dest → $src"
}

# copy_if_missing <repo-relative source> <absolute destination> [mode]
# For files tools write to (secrets, settings): seed once, then leave alone.
copy_if_missing() {
  local src="$DOTFILES_DIR/$1" dest="$2" mode="${3:-644}"
  if [ -e "$dest" ]; then
    echo "exists   $dest (left as is)"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
  chmod "$mode" "$dest"
  echo "created  $dest"
}

# local_profile: the untracked shell file that tools may append to.
local_profile() {
  if [[ "${SHELL:-}" == */zsh ]]; then echo "$HOME/.zshrc.local"; else echo "$HOME/.bashrc.local"; fi
}
