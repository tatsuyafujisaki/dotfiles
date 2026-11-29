# Prompt & Git Information
autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats '%F{yellow}(%b)%f '
PS1=$'%B%F{green}%~%f%b ${vcs_info_msg_0_}\n%(?.%F{green}.%F{red})$%f '

# Shell Options
setopt prompt_subst nonomatch interactive_comments
export PROMPT_EOL_MARK=''
typeset -U path PATH

# Completion
autoload -Uz compinit && compinit -u
zstyle ':completion:*' matcher-list 'm:{[:lower:]}={[:upper:]}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

# Prevents creation of the .zsh_history file.
unset HISTFILE
SAVEHIST=0
# Note: "HISTSIZE=0" shouldn't be set, as it makes the previous command unavailable.

# Source profiles
DOTFILES_DIR="${DOTFILES_DIR:-${${(%):-%N}:A:h:h}}"
for f ($DOTFILES_DIR/shell/profiles/*.profile(N) ${DOTFILES_DIR:h}/private/private.profile(N)) source $f

# The following lines have been added by Docker Desktop > Settings > Configure shell completions > Install
fpath=(/Users/tatsuyafujisaki/.docker/completions $fpath)
autoload -Uz compinit
(( ${+_comps[docker]} )) || compinit
