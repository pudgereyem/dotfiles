# ~/.zshenv — PATH for NON-interactive shells.
#
# zsh reads this file for every invocation; .zshrc only for interactive ones.
# So anything a background process needs on PATH belongs here, not there:
#
#   ssh host "command"      non-interactive, non-login — reads only .zshenv
#   LaunchAgents            no .zshrc, no .zprofile
#   Claude Code sessions    run commands in non-interactive shells
#
# Without this, `npm` and friends resolve when you type them yourself and are
# mysteriously "command not found" to anything automated.

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# fnm owns node/npm/npx. Plain `fnm env` here sets PATH only; .zshrc re-runs it
# with --use-on-cd to add the directory hook that switches versions as you move
# around, which is interactive-only behaviour.
if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env)"
fi

# uv installs the default python/pip shims here.
[ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"
