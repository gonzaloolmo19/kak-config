# zk devuelve la ruta absoluta de la nota creada, independientemente de su título.
define-command -hidden zk-create -params 1..2 %{
    set-register z %sh{ zk new --print-path --no-input --title "$@" }
    evaluate-commands %sh{
        [ -f "$kak_reg_z" ] || echo "fail 'zk new: see *debug*'"
    }
}

define-command zk-new -params 1..2 -docstring 'zk-new <title> [directory]: create and open a note' %{
    evaluate-commands -save-regs z %{
        zk-create %arg{@}
        edit -existing -- %reg{z}
    }
}

define-command -hidden zk-link -params 1 %{
    evaluate-commands -save-regs z %{
        set-register z %sh{ realpath --relative-to="$(dirname "$kak_buffile")" -- "$1" }
        execute-keys 'i[](<lt><c-r>z>)<esc>h<a-f>];i'
    }
}

define-command zk-insert-new-node-link -params 1..2 -docstring 'Create a note and insert a link to it' %{
    evaluate-commands -save-regs z %{
        zk-create %arg{@}
        zk-link %reg{z}
    }
}

define-command zk-insert-link -docstring 'Insert a link to a note' %{
    prompt -menu -shell-script-candidates 'zk list --format path --quiet' 'node: ' %{ zk-link %val{text} }
}

declare-user-mode zk
map global zk n ':zk-new ' -docstring 'create and open a note'
map global zk l ':zk-insert-link<ret>' -docstring 'link to a note'
map global zk k ':zk-insert-new-node-link ' -docstring 'link to a new note'
hook global WinSetOption filetype=markdown %{
    map window user n ':enter-user-mode zk<ret>' -docstring 'zk mode'
    hook -once -always window WinSetOption filetype=.* %{ unmap window user n }
}
