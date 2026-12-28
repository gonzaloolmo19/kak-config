evaluate-commands %sh{
    if command -v rg >/dev/null; then
        echo "set-option global grepcmd 'rg --vimgrep --smart-case --color=never'"
    fi
    if command -v kak-tree-sitter >/dev/null; then
        kak-tree-sitter -dks --with-highlighting --init "$kak_session"
    fi
}

set-option global makecmd 'make -j"$(nproc)"'

# Relative line numbers
add-highlighter global/ number-lines -relative -hlcursor

set-option global tabstop 4

add-highlighter global/trailing-spaces regex \h+$ 0:TrailingWhitespace
add-highlighter global/wrap wrap -word -indent

# El resaltado de ventana se aplica después del de Tree-sitter (buffer).
hook global WinSetOption filetype=(python|c|cpp|go) %{
    add-highlighter window/matching show-matching -previous
    hook -once -always window WinSetOption filetype=.* %{ remove-highlighter window/matching }
}

# Hacer que el cursor siempre tenga 8 columnas y filas hacia arriba
# y hacia abajo
set-option global scrolloff 8,8

# En inserción solo cambia el cursor; la selección conserva los colores del código.
hook global ModeChange (push|pop):.*:insert %{
    set-face window PrimaryCursor "%opt{crust},%opt{green}+F"
    set-face window SecondaryCursor "%opt{crust},%opt{teal}+F"
    set-face window PrimaryCursorEol PrimaryCursor
    set-face window SecondaryCursorEol SecondaryCursor
}
hook global ModeChange (push|pop):insert:.* %{
    unset-face window PrimaryCursor
    unset-face window SecondaryCursor
    unset-face window PrimaryCursorEol
    unset-face window SecondaryCursorEol
}
