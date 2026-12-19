# set emacs keybinding
bindkey -e


# Delete key (sent as ESC [ 3 ~); unbound in the emacs keymap, so it typed '~'
bindkey '^[[3~' delete-char
