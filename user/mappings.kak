map global user / ':grepfile<ret>' -docstring 'search current file'
map global user b ':open_buffer_picker<ret>' -docstring 'pick buffer'
map global user f ':file-picker<ret>' -docstring 'pick file'
map global user F ':open_rg_picker<ret>' -docstring 'search project'
map global user g ':grep ' -docstring 'grep with options'
map global user c ':comment-line<ret>' -docstring 'toggle line comments'
map global user = ':format-buffer<ret>' -docstring 'format buffer'
map global user m ':make<ret>' -docstring 'build project'
map global user j ':just ' -docstring 'run just recipe'
map global user k ':code-check<ret>' -docstring 'check code'
map global user r ':code-test<ret>' -docstring 'run tests'
map global user a ':alt<ret>' -docstring 'switch header/source or Go test'
harpoon-add-bindings

# Usar el mismo portapapeles al copiar y al pegar.
evaluate-commands %sh{
    if [ -n "$WAYLAND_DISPLAY" ] && command -v wl-copy >/dev/null && command -v wl-paste >/dev/null; then
        copy='wl-copy'
        paste='wl-paste --no-newline'
    elif [ -n "$DISPLAY" ] && command -v xclip >/dev/null; then
        copy='xclip -selection clipboard -i'
        paste='xclip -selection clipboard -o'
    else
        exit 0
    fi
    printf "map global user y '<a-|>%s<ret>' -docstring 'copy to clipboard'\n" "$copy"
    printf "map global user p '!%s<ret>' -docstring 'paste from clipboard'\n" "$paste"
}
