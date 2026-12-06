# Avoids creation of the .zsh_sessions directory.
# Executing this line in .zshrc is too late to prevent the creation of the .zsh_sessions directory. https://superuser.com/a/1610999
export SHELL_SESSIONS_DISABLE=1

# Initializes Homebrew environment
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv zsh)"
