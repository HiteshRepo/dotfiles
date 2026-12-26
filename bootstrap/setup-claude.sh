#!/usr/bin/env bash
# Link personal Claude Code config (rules, agents, commands, hooks, scripts, skills)
# into ~/.claude. Skills are linked one by one so work skills can sit beside them
# as plain folders that never end up in this repo.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

CLAUDE_HOME="$HOME/.claude"
mkdir -p "$CLAUDE_HOME/skills"

for dir in rules agents commands hooks scripts; do
  link_path "config/claude/$dir" "$CLAUDE_HOME/$dir"
done

for skill in "$DOTFILES_DIR"/config/claude/skills/*/; do
  name="$(basename "$skill")"
  link_path "config/claude/skills/$name" "$CLAUDE_HOME/skills/$name"
done

# Claude Code writes to settings.json (model, plugins), so seed it once instead of
# linking: work plugins enabled later must not land in this repo.
copy_if_missing config/claude/settings.json "$CLAUDE_HOME/settings.json"
