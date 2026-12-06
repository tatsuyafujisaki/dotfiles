#!/bin/zsh
setopt err_exit no_unset pipe_fail

dotfiles_dir="${0:A:h}"

mkdir -p \
  "$HOME/.claude" \
  "$HOME/.gemini" \
  "$HOME/Library/Application Support/Antigravity IDE/User"

ln -f -s "$dotfiles_dir/agents/AGENTS.md" "$HOME/.claude/CLAUDE.md"
ln -f -s "$dotfiles_dir/agents/AGENTS.md" "$HOME/.gemini/GEMINI.md"
ln -f -s "$dotfiles_dir/antigravity/ide/settings.json" "$HOME/Library/Application Support/Antigravity IDE/User/settings.json"
ln -f -s "$dotfiles_dir/git/.gitconfig" "$HOME/.gitconfig"
ln -f -s "$dotfiles_dir/shell/.zprofile" "$HOME/.zprofile"
ln -f -s "$dotfiles_dir/shell/.zshrc" "$HOME/.zshrc"

# Disables the "Last login: ..." message in new terminal sessions.
touch "$HOME/.hushlogin"
