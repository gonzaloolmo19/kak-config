# Mantener el autoload del sistema: contiene los módulos de Kakoune.
source "%val{config}/user/options.kak"
source "%val{config}/user/just.kak"
source "%val{config}/user/harpoon.kak"
source "%val{config}/user/file_pickers.kak"
source "%val{config}/user/small_commands.kak"
source "%val{config}/user/tal.kak"
source "%val{config}/user/languages.kak"
source "%val{config}/user/mappings.kak"

# Ninguna descarga ni compilación durante el arranque.
evaluate-commands %sh{
    if [ -r "$kak_config/plugins/plug.kak/rc/plug.kak" ]; then
        echo 'source "%val{config}/user/plugins.kak"'
    fi
    if command -v kak-lsp >/dev/null; then
        echo 'source "%val{config}/user/lsp.kak"'
    fi
    if command -v zk >/dev/null; then
        echo 'source "%val{config}/user/zk.kak"'
    fi
    if [ -n "$ZELLIJ" ] && command -v zellij >/dev/null; then
        echo 'source "%val{config}/user/zellij.kak"'
        if command -v broot >/dev/null; then
            echo 'source "%val{config}/user/broot.kak"'
        fi
    fi
}

# Los dos servidores definen colores al arrancar. Aplicar el tema al final.
colorscheme catppuccin_mocha
