#!/usr/bin/env bash
# Symlink shell, git and SSH config from this repo into $HOME.
# Existing files are moved aside with a .pre-dotfiles.<timestamp> suffix.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

link_path config/shell/bashrc "$HOME/.bashrc"
link_path config/shell/bash_profile "$HOME/.bash_profile"
link_path config/shell/zshrc "$HOME/.zshrc"
link_path config/git/gitconfig "$HOME/.gitconfig"
link_path bin/claude-session-cleaner.sh "$HOME/claude-session-cleaner.sh"

mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
link_path config/ssh/config "$HOME/.ssh/config"

# Untracked companions: work settings and secrets live here.
copy_if_missing config/shell/bashrc.local.example "$HOME/.bashrc.local" 600
touch "$HOME/.zshrc.local" "$HOME/.gitconfig.local" "$HOME/.ssh/config.local"
chmod 600 "$HOME/.zshrc.local" "$HOME/.ssh/config.local"

echo
echo "Fill in ~/.bashrc.local, ~/.gitconfig.local and ~/.ssh/config.local for work settings."
