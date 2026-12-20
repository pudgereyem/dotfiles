# dotfiles

Dotfiles used by @pudgereyem.

### About

- Installs Homebrew (if missing) and everything in the `Brewfile` (CLI tools, apps, fonts)
- Installs and configures zsh (oh-my-zsh + plugins, starship prompt)
- Installs Node via `fnm` and a default Python via `uv`
- Symlinks `.zshenv`, `.zshrc`, `.gitconfig` and `.gitignore_global` into `~`
- Puts Homebrew, `fnm`'s node and `uv`'s python on PATH for **non-interactive**
  shells too (`.zshenv`), so ssh commands, LaunchAgents and agent sessions don't
  hit `command not found` for tools that work fine when you type them
- Points iTerm2 at the profile in `iterm2_profile/`
- Sets a few OSX settings (optional)

> FYI: Certain Applications such as `1Password`, `Dropbox`, etc I have chosen to install manually.

### New machine setup

1. Sign into your password manager and browser first — everything else
   authenticates through them. If using 1Password, enable its SSH agent
   (Settings → Developer → _Use the SSH agent_).
2. Install Xcode Command Line Tools (Homebrew needs them):
   ```sh
   xcode-select --install
   ```
3. Clone and install:
   ```sh
   git clone https://github.com/pudgereyem/dotfiles ~/code/dotfiles
   cd ~/code/dotfiles
   ./install.sh
   ```
4. Restart the terminal (or run `exec zsh`), then authenticate GitHub:
   ```sh
   gh auth login
   ```
   Git uses `gh` as its credential helper, so this covers git push/pull too.
   Grant access to any organisation whose repositories you need to push to.
5. Clone the private Claude Code config and link it (needs the sign-in above):
   ```sh
   git clone https://github.com/pudgereyem/claude-config ~/code/claude-config
   ~/code/claude-config/install.sh
   ```
   Re-running the dotfiles `install.sh` picks it up from then on. See that
   repo's README for why it is separate and private.
6. Optional: turn on commit signing via 1Password — steps are commented
   inline in `.gitconfig`.
7. Review and run the OSX settings (see below), then log out/in.

Re-running `./install.sh` later is idempotent — it re-applies everything safely.

### Local config

This repository is public, so anything machine- or client-specific stays out of it
and goes in a local file instead. `install.sh` seeds both from their examples on
first run and never overwrites them afterwards.

| File | Sourced by | Holds |
| - | - | - |
| `~/.zshrc.local` | `.zshrc` | Machine-specific paths (Flutter, adb, …) |
| `~/.gitconfig.local` | `.gitconfig` (last `[include]`, so it overrides) | Client remotes, `insteadOf` rules, per-machine signing |

```sh
cp .zshrc.local.example ~/.zshrc.local
cp .gitconfig.local.example ~/.gitconfig.local
```

### Headless machines

On a machine with nobody at the keyboard (an always-on agent host, a build box),
deviate from the setup above in three places:

1. **Skip the 1Password SSH agent** in step 1. It needs the desktop app unlocked
   and approves each key use interactively, so `git push` hangs. Use an on-disk
   key instead: `ssh-keygen -t ed25519`, then add it to GitHub and GitLab.
2. **Skip commit signing** (step 5) for the same reason.
3. **Keep git off the GUI editor** in `~/.zshrc.local`. `EDITOR="code --wait"`
   never returns when nobody can close the window, and git is what opens it
   unattended (`commit` without `-m`, `rebase -i`, a merge conflict):
   ```sh
   export GIT_EDITOR="vim"
   ```
   That leaves `EDITOR` alone, so VS Code still opens when you sit down at the
   machine yourself — only git stops waiting on it. Override `EDITOR` too if the
   machine has no GUI session at all.

Also skip the GUI casks in the `Brewfile` that such a machine can't use.

### OSX settings

You can configure a few settings in OSX by running the `.macos` file. It's based on [mths.be/macos](https://mths.be/macos), but I've removed most of it to keep it simple.

```sh
./.macos
```

Make sure to walk through the file before running it!
