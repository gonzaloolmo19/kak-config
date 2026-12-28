define-command -hidden open_buffer_picker %{
    prompt -menu -buffer-completion 'buffer: ' %{ buffer %val{text} }
}

define-command file-picker -docstring 'Open a project file' %{
    prompt -menu -shell-script-candidates %{
        if command -v fd >/dev/null; then
            fd --type f --color never
        elif command -v rg >/dev/null; then
            rg --files
        else
            find . -name .git -prune -o -type f -print
        fi
    } 'file: ' %{ edit -existing -- %val{text} }
}

# :grep pasa cada argumento por separado y ofrece saltos con Intro en *grep*.
define-command -hidden open_rg_picker %{
    prompt 'search: ' %{ grep -- %val{text} . }
}
