
define-command br-vert -docstring 'Open broot in a vertical split' %{
    zellij-action new-pane -cd right -- broot
}

define-command br-hor -docstring 'Open broot in a horizontal split' %{
    zellij-action new-pane -cd down -- broot
}

map global user t ':br-vert<ret>' -docstring 'broot vertical'
map global user T ':br-hor<ret>' -docstring 'broot horizontal'
