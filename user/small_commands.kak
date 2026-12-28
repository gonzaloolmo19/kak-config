
define-command grepfile -docstring 'Search the current file on disk' %{
    prompt 'grep: ' %{ grep -- %val{text} %val{buffile} }
}

