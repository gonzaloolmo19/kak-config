# La detección nativa solo cubre .py, no los stubs ni los scripts de Windows.
hook global BufCreate .*\.(pyi|pyw) %{ set-option buffer filetype python }

hook global BufSetOption filetype=(ruby|nim|elixir) %{
    set-option buffer indentwidth 2
}
hook global BufSetOption filetype=(go|makefile|gas) %{
    set-option buffer indentwidth 0
    set-option buffer aligntab true
}

# Sin smarttab, convertir Tab a espacios con el ancho del buffer.
hook -group expand-tabs global WinSetOption filetype=(rust|markdown|kak|lisp|scheme|sh|perl|ruby|java|python|nim|haskell|elixir|c|cpp) %{
    hook -group spaces window InsertChar \t %{ execute-keys -draft "h%opt{indentwidth}@" }
    hook -once -always window WinSetOption filetype=.* %{ remove-hooks window spaces }
}

hook global BufSetOption filetype=rust %{ set-option buffer formatcmd rustfmt }

declare-option str code_checkcmd
declare-option str code_testcmd

# El entorno virtual activo tiene prioridad sobre las herramientas de Mason.
declare-option -hidden str python_formatter %sh{
    PATH="$PATH:${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/bin"
    if command -v ruff >/dev/null; then
        printf 'PATH="$PATH:${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/bin" ruff format'
    elif command -v black >/dev/null; then
        printf 'black --quiet'
    fi
}
declare-option -hidden str python_checker %sh{
    PATH="$PATH:${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/bin"
    if command -v ruff >/dev/null; then
        printf 'PATH="$PATH:${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/bin" ruff check --output-format=concise'
    else
        printf 'python -m py_compile'
    fi
}

hook global BufSetOption filetype=python %{
    set-option buffer indentwidth 4
    set-option buffer formatcmd %sh{
        if [ -n "$kak_opt_python_formatter" ]; then
            printf '%s --stdin-filename %s -' "$kak_opt_python_formatter" "$kak_quoted_buffile"
        fi
    }
    set-option buffer code_checkcmd %sh{ printf '%s %s' "$kak_opt_python_checker" "$kak_quoted_buffile" }
    set-option buffer code_testcmd 'python -m pytest -q'
}

hook global BufSetOption filetype=(c|cpp) %{
    set-option buffer indentwidth 4
    set-option buffer formatcmd %sh{ printf 'clang-format --style=file --assume-filename=%s' "$kak_quoted_buffile" }
    set-option buffer code_checkcmd %sh{
        case "$kak_opt_filetype" in
            c)   compiler='cc -x c' ;;
            cpp) compiler='c++ -x c++' ;;
        esac
        printf '%s -Wall -Wextra -fsyntax-only %s' "$compiler" "$kak_quoted_buffile"
    }
    set-option buffer code_testcmd 'make test'
}

hook global BufSetOption filetype=go %{
    set-option buffer formatcmd gofmt
    set-option buffer code_checkcmd 'go vet ./...'
    set-option buffer code_testcmd 'go test ./...'
}

# Además de GCC/Clang, reconocer «vet: archivo:línea:columna: …» y Ruff.
set-option global make_error_pattern '^(?:vet: )?([^:\n]+):(\d+):(?:(\d+):)? (?!warning:)(?!note:)(\N+)'

# :make ejecuta en segundo plano y sus argumentos se pasan sin reinterpretarlos.
define-command -hidden code-task -params 1 %{
    evaluate-commands %sh{
        if [ -z "$1" ]; then
            echo "fail 'No task configured for this filetype'"
        elif [ "$kak_modified" = true ]; then
            echo "fail 'Save the file first (:w)'"
        fi
    }
    set-option local makecmd %arg{1}
    make
}

define-command code-check -docstring 'Check the file or Go module on disk' %{ code-task %opt{code_checkcmd} }
define-command code-test -docstring 'Run project tests from the current directory' %{ code-task %opt{code_testcmd} }
