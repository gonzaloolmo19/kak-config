# Usar el script de la misma versión que el ejecutable, no otra copia de plug.kak.
evaluate-commands %sh{ kak-lsp }
set-option global lsp_timeout 1800
set-option global modelinefmt "%opt{lsp_modeline} %opt{modelinefmt}"

# El TOML antiguo tiene prioridad sobre lsp_servers. No modificarlo ni cambiar
# XDG_CONFIG_HOME (los servidores necesitan ver la configuración del usuario).
set-option global lsp_cmd %sh{
    printf 'PATH="$PATH:${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/bin" kak-lsp'
    if [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/kak-lsp/kak-lsp.toml" ]; then
        printf ' --config /dev/null --timeout "$kak_opt_lsp_timeout"'
    fi
}

hook -group server-clangd global User LSPDefaultConfig=(c|cpp) %{
    set-option buffer lsp_servers %{
        [clangd]
        args = ["--background-index", "--clang-tidy", "--log=error"]
        root_globs = ["compile_commands.json", "compile_flags.txt", ".clangd", "CMakeLists.txt", ".git", ".hg"]
    }
}

hook -group server-gopls global User LSPDefaultConfig=go %{
    set-option buffer lsp_insert_spaces false
    set-option buffer lsp_servers %{
        [gopls]
        root_globs = ["go.work", "go.mod", ".git", ".hg"]
        settings_section = "gopls"
        [gopls.settings.gopls]
        usePlaceholders = true
        hints.parameterNames = true
        hints.compositeLiteralFields = true
    }
}

hook -group server-basedpyright-langserver global User LSPDefaultConfig=python %{
    set-option buffer lsp_servers %{
        [basedpyright-langserver]
        args = ["--stdio"]
        root_globs = ["pyrightconfig.json", "pyproject.toml", "setup.py", "requirements.txt", ".venv", ".git", ".hg"]
        [basedpyright-langserver.settings.basedpyright.analysis]
        typeCheckingMode = "standard"
    }
}
hook -group server-pyright-langserver global User LSPDefaultConfig=python %{
    set-option buffer lsp_servers %{
        [pyright-langserver]
        args = ["--stdio"]
        root_globs = ["pyrightconfig.json", "pyproject.toml", "setup.py", "requirements.txt", ".venv", ".git", ".hg"]
    }
}

hook -group server-zk global User LSPDefaultConfig=markdown %{
    set-option buffer lsp_servers %{
        [zk]
        args = ["lsp"]
        root_globs = [".zk"]
    }
}

# Conservar los perfiles nativos de los demás lenguajes solo si están instalados.
evaluate-commands %sh{
    PATH="$PATH:${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/bin"
    keep=''
    for pair in rust:rust-analyzer ruby:solargraph java:jdtls sh:bash-language-server \
                latex:texlab nim:nimlsp haskell:haskell-language-server elixir:elixir-ls; do
        if command -v "${pair#*:}" >/dev/null; then
            keep="$keep(?!${pair%:*})"
        fi
    done
    if command -v basedpyright-langserver >/dev/null; then
        echo 'remove-hooks global server-pyright-langserver'
    elif command -v pylsp >/dev/null && ! command -v pyright-langserver >/dev/null; then
        keep="$keep(?!python)"
    fi
    # Los lookahead de Kakoune solo admiten literales; java también es prefijo de javascript.
    echo 'remove-hooks global lsp-filetype-javascript'
    printf 'remove-hooks global lsp-filetype-%s.*\n' "$keep"
    for server in clangd gopls basedpyright-langserver pyright-langserver zk; do
        command -v "$server" >/dev/null || printf 'remove-hooks global server-%s\n' "$server"
    done
}

lsp-enable
lsp-inlay-hints-enable global
lsp-auto-signature-help-enable

map global user l ':enter-user-mode lsp<ret>' -docstring 'LSP mode'
# Pyright no ofrece formato: usar el mismo comando que con Espacio =.
hook global WinSetOption filetype=python %{
    map window lsp f '<esc>:format-buffer<ret>' -docstring 'format with Ruff or Black'
    hook -once -always window WinSetOption filetype=.* %{ unmap window lsp f }
}
map global goto d '<esc>:lsp-definition<ret>' -docstring 'definition'
map global goto r '<esc>:lsp-references<ret>' -docstring 'references'
map global goto y '<esc>:lsp-type-definition<ret>' -docstring 'type definition'
map global object a '<a-semicolon>lsp-object<ret>' -docstring 'LSP symbol'
map global object <a-a> '<a-semicolon>lsp-object<ret>' -docstring 'LSP symbol'
map global object f '<a-semicolon>lsp-object Function Method<ret>' -docstring 'function or method'
map global object t '<a-semicolon>lsp-object Class Interface Module Namespace Struct<ret>' -docstring 'type or module'
map global object d '<a-semicolon>lsp-diagnostic-object error warning<ret>' -docstring 'errors and warnings'
map global object D '<a-semicolon>lsp-diagnostic-object error<ret>' -docstring 'errors'

map global insert <tab> '<a-;>:try lsp-snippets-select-next-placeholders catch %{ execute-keys -with-hooks <lt>tab> }<ret>' -docstring 'next placeholder or indent'
hook global InsertCompletionShow .* %{
    map window insert <tab> <c-n>
    map window insert <s-tab> <c-p>
}
hook global InsertCompletionHide .* %{
    unmap window insert <tab> <c-n>
    unmap window insert <s-tab> <c-p>
}
