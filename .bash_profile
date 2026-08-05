#!/bin/bash

# Load ~/.bash_prompt, ~/.exports, ~/.aliases and ~/.functions
for file in ~/.{bash_prompt,exports,aliases,functions}; do
  [ -r "$file" ] && source "$file"
done
unset file

# Language for command line tools
export LANG=en_US.UTF-8

# Homebrew
export PATH=/usr/local:/usr/local/bin:/usr/local/sbin:$PATH
eval "$(/opt/homebrew/bin/brew shellenv)"

# Brew bash completion (needs bash >= 4.1, i.e. `brew install bash`, not Apple's 3.2)
[[ -r "$(brew --prefix)/etc/profile.d/bash_completion.sh" ]] && . "$(brew --prefix)/etc/profile.d/bash_completion.sh"

# Git completion. bash-completion@2 deliberately ships no `git` spec: git provides
# its own. Homebrew git drops it in etc/bash_completion.d (auto-loaded above), but
# Apple's git hides it under the active developer dir, so derive it from exec-path.
if ! complete -p git &>/dev/null; then
  git_completion="$(dirname "$(dirname "$(git --exec-path 2>/dev/null)")")/share/git-core/git-completion.bash"
  [ -r "$git_completion" ] && . "$git_completion"
  unset git_completion
fi

# Iterm2 shell integration
test -e "${HOME}/.iterm2_shell_integration.bash" && source "${HOME}/.iterm2_shell_integration.bash"

# Disable annoying apple message "The default interactive shell is now zsh."
export BASH_SILENCE_DEPRECATION_WARNING=1

# Rbenv
eval "$(rbenv init --no-rehash -)"

# # Source extra at last
[ -r ~/.extra ] && source ~/.extra
