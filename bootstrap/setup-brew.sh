#!/usr/bin/env bash
# Install Homebrew (macOS) and the personal Brewfile.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

if [[ "$OSTYPE" != "darwin"* ]]; then
  echo "Not macOS — skipping Homebrew"
  exit 0
fi

if ! command -v brew &>/dev/null; then
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  else
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
fi

brew bundle --file="$DOTFILES_DIR/config/brew/Brewfile"
