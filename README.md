# Dotfiles

Clone this repo in any folder, and then run the config scripts.

## Configure MacOS

```bash
./configure_osx.sh
```

## Configure bash profile, prompts, etc ...

Link dotfiles to `~`

```bash
./configure_dotfiles.sh
```

## Install osx deps (brew...)

```bash
./install_deps.sh
```

## Install brew formulas

```bash
./install_brew_formulas.sh
```

## Configure Git

```bash
git config --global core.excludesfile ~/.gitignore_global
git config --global core.editor "code --wait"
```

## Change MacOS Machine Name

```bash
scutil --set ComputerName "MACHINE-NAME"
scutil --set LocalHostName "MACHINE-NAME"
scutil --set HostName "MACHINE-NAME.local"
```

## Change MacOS Default Shell

```bash
chsh -s /bin/bash
```

## Setup Iterm

Just load the `iTerm2Settings.json` into Iterm2.

## Setup VSCode

Just turn on the `Settings Sync` on VSCode with Github auth.

## Setup Claude Code status line

`configure_dotfiles.sh` symlinks `claude/statusline-command.sh` to `~/.claude/statusline-command.sh`.
Then add this to `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline-command.sh"
  }
}
```

It shows: model + effort level, git branch (with dirty marker), session usage (with time until reset), weekly usage, and context window fill. Requires `jq`.
