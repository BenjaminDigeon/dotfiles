#!/bin/bash

# Symlink each dotfile in the home directory
# TODO : Backup existing dotfile first

for name in .{bash_prompt,exports,aliases,functions,bashrc,bash_profile,gitconfig,gitignore_global,extra,alacritty.yml,tmux.conf}; do
  source="$PWD/$name"
  target="$HOME/$name"
  echo "-----> Symlinking $source to $target"
  ln -s "$source" "$target"
done

# Claude Code status line script
mkdir -p "$HOME/.claude"
echo "-----> Symlinking $PWD/claude/statusline-command.sh to $HOME/.claude/statusline-command.sh"
ln -s "$PWD/claude/statusline-command.sh" "$HOME/.claude/statusline-command.sh"
