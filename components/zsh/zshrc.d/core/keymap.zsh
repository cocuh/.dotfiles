# set emacs keybinding
bindkey -e

# Editing keys that the emacs keymap leaves unbound. Unbound escape sequences
# get partly swallowed and the tail (e.g. '~') is inserted as text.
# Variants cover kitty/xterm, application cursor mode, and rxvt/tmux.

# Home / End
bindkey '^[[H'  beginning-of-line
bindkey '^[OH'  beginning-of-line
bindkey '^[[1~' beginning-of-line
bindkey '^[[7~' beginning-of-line
bindkey '^[[F'  end-of-line
bindkey '^[OF'  end-of-line
bindkey '^[[4~' end-of-line
bindkey '^[[8~' end-of-line

# Insert / Delete
bindkey '^[[2~' overwrite-mode
bindkey '^[[3~' delete-char

# Ctrl-Delete / Alt-Delete: delete the next word
bindkey '^[[3;5~' kill-word
bindkey '^[[3;3~' kill-word
bindkey '^[[3^'   kill-word

# PageUp / PageDown: walk history
bindkey '^[[5~' up-line-or-history
bindkey '^[[6~' down-line-or-history

# Shift-Tab: step back through completion candidates
bindkey '^[[Z' reverse-menu-complete
