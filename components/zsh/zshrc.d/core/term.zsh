# ssh passes TERM through, and hosts without its terminfo entry (e.g. xterm-kitty
# on fresh containers) make ZLE redraw garbage; fall back to a universal entry.
# Assigning TERM makes zsh reload terminfo, so this takes effect immediately.
if (( $+commands[infocmp] )) && ! infocmp "$TERM" &>/dev/null; then
    export TERM=xterm-256color
fi

# A TUI killed before it disables the kitty keyboard protocol leaves keys
# encoded as CSI ... u; ZLE can't parse those and inserts the tail ("428u").
function term_reset_kitty_keyboard {
    [[ $TERM == dumb ]] || printf '\e[=0u'
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd term_reset_kitty_keyboard
