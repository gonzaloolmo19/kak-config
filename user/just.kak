define-command just -params .. -docstring 'Run a just recipe in *make*' %{
    set-option local makecmd just
    make %arg{@}
}
alias global j just
