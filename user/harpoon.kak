declare-option str-list harpoon_files

define-command harpoon-add -docstring 'Add the current file to the list of harpoons' %{
    evaluate-commands %sh{
        case $kak_buffile in
            /*) ;;
            *) echo "fail 'Harpoon requires a file'"; exit ;;
        esac
        eval set -- "$kak_quoted_opt_harpoon_files"
        index=1
        for file do
            if [ "$file" = "$kak_buffile" ]; then
                echo "fail 'Already harpooned at index $index'"
                exit
            fi
            index=$((index + 1))
        done
        echo "echo '$index:' %val{buffile}"
    }
    set-option -add global harpoon_files %val{buffile}
}

define-command harpoon-nav -params 1 -docstring 'harpoon-nav <index>: open a bookmarked file' %{
    evaluate-commands %sh{
        index=$1
        eval set -- "$kak_quoted_opt_harpoon_files"
        pos=1
        for file do
            if [ "$pos" = "$index" ]; then
                printf "edit -- '%s'\n" "$(printf %s "$file" | sed "s/'/''/g")"
                exit
            fi
            pos=$((pos + 1))
        done
        echo "fail 'No harpoon at that index'"
    }
}

define-command harpoon-show-list -docstring 'Edit the list of harpoons; save with :w' %{
    evaluate-commands -save-regs h %{
        evaluate-commands %sh{
            [ -n "$kak_opt_harpoon_files" ] || echo "fail 'No harpoons are set'"
        }
        set-register h %sh{
            eval set -- "$kak_quoted_opt_harpoon_files"
            index=1
            for file do
                printf '%s: %s\n' "$index" "$file"
                index=$((index + 1))
            done
        }
        edit -scratch *harpoon*
        execute-keys '%"hRgg'
    }
}

define-command -hidden harpoon-update-from-list %{
    evaluate-commands -save-regs h %{
        try %{
            execute-keys -draft -save-regs '' '%s^\d+: \K\N+<ret>"hy'
            set-option global harpoon_files %reg{h}
            harpoon-show-list
        } catch %{
            execute-keys -draft '%<a-k>\A\s*\z<ret>'
            set-option global harpoon_files
            delete-buffer! *harpoon*
        }
        echo 'Updated harpoons'
    }
}

define-command harpoon-add-bindings -docstring "Add convenient keybindings for navigating harpoons" %{
  map global normal <a-1> ":harpoon-nav 1<ret>"
  map global normal <a-2> ":harpoon-nav 2<ret>"
  map global normal <a-3> ":harpoon-nav 3<ret>"
  map global normal <a-4> ":harpoon-nav 4<ret>"
  map global normal <a-5> ":harpoon-nav 5<ret>"
  map global normal <a-6> ":harpoon-nav 6<ret>"
  map global normal <a-7> ":harpoon-nav 7<ret>"
  map global normal <a-8> ":harpoon-nav 8<ret>"
  map global normal <a-9> ":harpoon-nav 9<ret>"

  map global user h ":harpoon-add<ret>" -docstring "add harpoon"
  map global user H ":harpoon-show-list<ret>" -docstring "show harpoons"
}

hook global BufCreate \*harpoon\* %{
  map buffer normal <ret> ':harpoon-nav %val{cursor_line}<ret>'
  map buffer normal <esc> ':delete-buffer! *harpoon*<ret>'
  alias buffer write harpoon-update-from-list
  alias buffer w harpoon-update-from-list
  add-highlighter buffer/harpoon-indices regex ^\d+: 0:function
}
