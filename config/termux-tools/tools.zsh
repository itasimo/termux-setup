# Termux tools — sourced from ~/.zshrc. Puts the tool scripts on PATH and
# binds Ctrl-O to the fzf command palette.
export PATH="$HOME/.config/termux-tools/bin:$PATH"

# Ctrl-O → fuzzy tools menu
_tmenu_widget() { zle -I; tmenu; zle reset-prompt; }
zle -N _tmenu_widget
bindkey '^o' _tmenu_widget

# short aliases
alias ssh-pick='sshm'
alias kill-pick='fkill'
