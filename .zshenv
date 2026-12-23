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
#
# Guarded, because zsh reads this file again for every nested shell. Both
# `brew shellenv` and `fnm env` PREPEND to PATH, so without the guard a loop
# that spawns shells grows PATH on every iteration until it exceeds the
# environment size limit — at which point exec fails for everything, including
# /bin/sleep. `fnm env` also mints a new multishell directory each time.
# The flag is exported, so child shells see it and skip the block.

if [ -z "${__ZSHENV_PATH_DONE:-}" ]; then
  export __ZSHENV_PATH_DONE=1

  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi

  # fnm owns node/npm/npx. Plain `fnm env` here sets PATH only; .zshrc re-runs
  # it with --use-on-cd to add the directory hook that switches versions as you
  # move around, which is interactive-only behaviour.
  if command -v fnm >/dev/null 2>&1; then
    eval "$(fnm env)"
  fi

  # uv installs the default python/pip shims here; ~/bin holds hand-written
  # scripts, including the ones LaunchAgents call.
  [ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"
  [ -d "$HOME/bin" ] && export PATH="$HOME/bin:$PATH"
fi
