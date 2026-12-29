# Bloodfy nativo para Windows x64

O instalador NSIS cria um atalho no menu Iniciar e instala o Bloodfy e suas DLLs para o usuário atual. O aplicativo guarda as preferências em `%APPDATA%\Bloodfy` e os dados e o cache em `%LOCALAPPDATA%\Bloodfy`.

## Compilar no Linux

Use Blood 0.0.23, Clang/LLVM com LLD, Python 3, GLib, Wine e as fontes DejaVu com a licença. Use `BLOODFY_DEJAVU_DIR` e `BLOODFY_DEJAVU_LICENSE` se os caminhos padrão do Arch Linux não estiverem disponíveis. Prepare o SDK e o CRT x64 com `xwin splat`. Em uma árvore MSYS2 UCRT64, instale GTK 4, mpv, TagLib, OpenSSL, FFmpeg, libgomp e NSIS com suas dependências. O build converte as exportações das DLLs em bibliotecas de importação para o linker MSVC.

```sh
BLOOD_WINDOWS_SDK=/caminho/sdk \
BLOOD_WINDOWS_UCRT=/caminho/ucrt64 \
WINEPREFIX=/caminho/prefixo-wine \
sh packaging/windows/build.sh
```

O instalador é gravado em `dist/`. Use um prefixo Wine de teste para instalá-lo antes de transferir para o Windows.

O controle por D-Bus/MPRIS e a persistência de credenciais via `secret-tool` dependem de recursos da edição Linux. Para validar esta edição, teste primeiro arquivos de áudio locais.
