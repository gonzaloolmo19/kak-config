# Kakoune para Python, C/C++ y Go

Configuración probada con Kakoune 2026.05.21 y kak-lsp 22. Abre `kak` desde la raíz del proyecto: las búsquedas, `:make` y las pruebas usan ese directorio. En Python, activa antes el entorno virtual.

## Instalación

```sh
git clone https://github.com/gonzaloolmo19/kak-config.git ~/.config/kak
```

El arranque no descarga nada. Para usar auto-pairs, smarttab y fzf.kak, instala el gestor y ejecuta `:plug-install` en Kakoune. Reinicia cuando termine.

```sh
git clone https://github.com/andreyorst/plug.kak.git ~/.config/kak/plugins/plug.kak
```

Instala `kak-lsp` por separado (`kakoune-lsp` en Arch). No hace falta compilar otra copia con plug.kak. Los servidores se configuran en `user/lsp.kak`; si existe `~/.config/kak-lsp/kak-lsp.toml`, esta configuración lo ignora sin modificarlo. Se busca primero en `PATH` y después en el directorio de Mason de Neovim.

| Lenguaje | Servidor | `Espacio =` | `Espacio k` | `Espacio r` |
| --- | --- | --- | --- | --- |
| Python | BasedPyright, Pyright o pylsp | Ruff o Black | `ruff check` o `python -m py_compile` | `python -m pytest -q` |
| C / C++ | clangd | clang-format | `cc` / `c++ -Wall -Wextra -fsyntax-only` | `make test` |
| Go | gopls | gofmt | `go vet ./...` | `go test ./...` |

El formato es manual: revisa los cambios antes de `:w`. Guarda antes de comprobar o probar. La salida aparece en `*make*`; pulsa Intro sobre una ubicación para saltar al código. La comprobación de C/C++ es solo del archivo; para opciones de compilación propias usa `:make` y proporciona `compile_commands.json` a clangd. clang-format busca `.clang-format` a partir del archivo.

## Atajos

- `gd`, `gr`, `gy`: definición, referencias y definición de tipo.
- `Espacio l`: menú LSP. `h` información, `a` acciones, `R` renombrar, `e` diagnósticos, `n`/`p` siguiente/anterior, `s` símbolos.
- `Tab` / `Mayús-Tab`: recorrer sugerencias. Fuera del menú, `Tab` salta al siguiente campo de un snippet o indenta.
- `Espacio c`: comentar o descomentar líneas. `Espacio a`: alternar cabecera/implementación o archivo/test de Go.
- `Espacio m` / `Espacio j`: compilar / elegir receta de `just`.
- `Espacio f` / `Espacio b`: archivos / buffers. `Espacio F` / `Espacio /`: buscar en el proyecto / archivo en disco. Intro en `*grep*` abre el resultado.
- `Espacio h` / `Espacio H`: añadir o editar marcadores de sesión. `Alt-1` a `Alt-9` para saltar.
- `Espacio y` / `Espacio p`: portapapeles de X11 (`xclip`) o Wayland (`wl-clipboard`).

Opcionales: `fd`, `rg`, `fzf` (`Espacio z`), Zellij (`Espacio w`), broot en Zellij (`Espacio t` / `T`) y `zk` en Markdown (`Espacio n`). Para diagnosticar problemas, abre `:buffer *debug*` o consulta `:lsp-capabilities` en un archivo de código.

## Resaltado con Tree-sitter

Para instalar [kak-tree-sitter](https://man.sr.ht/~hadronized/kak-tree-sitter/) y las gramáticas de los cuatro lenguajes, necesitas Cargo, Git y un compilador C/C++:

```sh
cargo install --locked kak-tree-sitter ktsctl
ktsctl sync python c cpp go
```

Abre una sesión nueva de Kakoune. El tema Catppuccin Mocha se aplica después de Tree-sitter y del LSP. Los lenguajes sin gramática mantienen el resaltado nativo. `:tree-sitter-version` consulta el servidor y `ktsctl query python` muestra los recursos instalados. Repite `ktsctl sync python c cpp go` al actualizar el servidor.
