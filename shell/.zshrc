# Prompt & Git Information
autoload -Uz add-zsh-hook vcs_info
add-zsh-hook precmd vcs_info
zstyle ':vcs_info:git:*' formats '%F{yellow}(%b)%f '
PS1=$'%B%F{green}%~%f%b ${vcs_info_msg_0_}\n%(?.%F{green}.%F{red})$%f '

# Shell Options
setopt prompt_subst nonomatch interactive_comments
export PROMPT_EOL_MARK=''
typeset -U path PATH

# Completion
# Docker Desktop > Settings > Configure shell completions installs completions here.
fpath=("$HOME/.docker/completions"(N-/) $fpath)
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
autoload -Uz compinit && compinit -u -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
zstyle ':completion:*' matcher-list 'm:{[:lower:]}={[:upper:]}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

# Prevents creation of the .zsh_history file.
unset HISTFILE
SAVEHIST=0
# Note: "HISTSIZE=0" shouldn't be set, as it makes the previous command unavailable.

# Source profiles
DOTFILES_DIR="${DOTFILES_DIR:-${${(%):-%N}:A:h:h}}"
for f ($DOTFILES_DIR/shell/profiles/*.zsh(N) ${DOTFILES_DIR:h}/private/private.zsh(N)) source $f
