source "%val{config}/plugins/plug.kak/rc/plug.kak"

plug-chain plug andreyorst/plug.kak noload \
    plug alexherbo2/auto-pairs.kak config %{ enable-auto-pairs } \
    plug andreyorst/smarttab.kak config %{
        require-module smarttab
        remove-hooks global expand-tabs
        hook global BufSetOption filetype=(rust|markdown|kak|lisp|scheme|sh|perl|ruby|java|python|nim|haskell|elixir|c|cpp) %{
            expandtab
            set-option buffer softtabstop %opt{indentwidth}
        }
        hook global BufSetOption filetype=(makefile|gas|go) noexpandtab
    } plug andreyorst/fzf.kak config %{
        map global user z ':fzf-mode<ret>' -docstring 'fzf mode'
    }
