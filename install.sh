#!/usr/bin/env bash

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# Install Homebrew + everything in the Brewfile
"$DOTFILES_DIR/brew.sh"

# Put Homebrew on PATH so the scripts below (and their tools like fnm)
# resolve, even on a first install where ~/.zshrc hasn't been sourced yet.
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Configure zsh
"$DOTFILES_DIR/zsh.sh"

# Configure iterm
"$DOTFILES_DIR/iterm.sh"

# Install node + a default python
"$DOTFILES_DIR/npm.sh"

# Symlink dotfiles
mkdir -p "$HOME/.config"
ln -sfnv "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
ln -sfnv "$DOTFILES_DIR/.gitconfig" "$HOME/.gitconfig"
ln -sfnv "$DOTFILES_DIR/.gitignore_global" "$HOME/.gitignore_global"
ln -sfnv "$DOTFILES_DIR/starship.toml" "$HOME/.config/starship.toml"

# Seed machine-local config on first run (never overwritten)
if [ ! -e "$HOME/.zshrc.local" ]; then
  cp -v "$DOTFILES_DIR/.zshrc.local.example" "$HOME/.zshrc.local"
fi
if [ ! -e "$HOME/.gitconfig.local" ]; then
  cp -v "$DOTFILES_DIR/.gitconfig.local.example" "$HOME/.gitconfig.local"
fi

# Merge the shared Claude Code permission rules into ~/.claude/settings.json.
# Not a symlink: that file also holds machine-local keys (autoMode environment,
# client details) that must stay out of this public repo. jq's `*` deep-merges
# with the base file winning, so re-running is idempotent.
if command -v jq &>/dev/null; then
  mkdir -p "$HOME/.claude"
  [ -e "$HOME/.claude/settings.json" ] || echo '{}' > "$HOME/.claude/settings.json"
  claude_settings_tmp="$(mktemp)"
  if jq -s '.[0] * .[1]' \
      "$HOME/.claude/settings.json" \
      "$DOTFILES_DIR/.claude/settings.base.json" > "$claude_settings_tmp"; then
    mv "$claude_settings_tmp" "$HOME/.claude/settings.json"
    echo "merged Claude Code settings into $HOME/.claude/settings.json"
  else
    rm -f "$claude_settings_tmp"
    echo "skipped Claude Code settings: could not merge JSON" >&2
  fi
else
  echo "skipped Claude Code settings: jq not installed" >&2
fi
