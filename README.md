# Bloodfy

Player independente para Linux escrito em Blood. A janela GTK 4, a biblioteca, a fila e os controles de mídia pertencem ao próprio Bloodfy. O áudio local usa libmpv e os metadados usam TagLib. Não é necessário instalar ou abrir o Spotifast.

## Instalar no Linux

### Pacote .deb (Ubuntu 26.04, amd64)

Na pasta em que baixou o pacote:

```sh
sudo apt install ./bloodfy_0.2.0_amd64.deb
```

### AppImage (x86_64)

```sh
chmod +x Bloodfy-0.2.0-x86_64.AppImage
./Bloodfy-0.2.0-x86_64.AppImage
```

O AppImage foi compilado para a base do Ubuntu 26.04 e usa a glibc e os drivers do sistema. Se o FUSE estiver indisponível, execute com `APPIMAGE_EXTRACT_AND_RUN=1`. Para as funções que dependem de programas externos, veja a lista de dependências abaixo.

### Compilar e instalar pelo terminal

Com o Blood e as dependências de compilação instalados, execute da pasta do projeto:

```sh
sh ./install.sh
```

O instalador executa os testes, compila e instala em `~/.local` por padrão. Use `--prefix DIRETÓRIO` para mudar o destino. A sessão gráfica precisa ter o diretório `bin` do prefixo no PATH.

Para instalar por uma tag publicada no GitHub, substitua `DONO/REPOSITÓRIO` pelo destino do projeto:

```sh
repo=DONO/REPOSITÓRIO
curl -fsSLo install-bloodfy.sh "https://raw.githubusercontent.com/$repo/v0.2.0/install.sh"
sh install-bloodfy.sh --repo "$repo" --ref v0.2.0
```

No Ubuntu 26.04, instale as dependências de compilação com:

```sh
sudo apt install build-essential clang lld pkg-config libgtk-4-dev libtag1-dev libmpv-dev libssl-dev
```

### Gerar pacotes

Execute em um ambiente Ubuntu 26.04 amd64 com as dependências acima e o Blood 0.0.23. Para gerar o `.deb`, instale também `dpkg-dev`. Para gerar a AppImage, disponibilize executáveis de [linuxdeploy](https://github.com/linuxdeploy/linuxdeploy/releases) e [appimagetool](https://github.com/AppImage/appimagetool/releases).

```sh
./packaging/build-deb.sh
LINUXDEPLOY=/caminho/linuxdeploy APPIMAGETOOL=/caminho/appimagetool ./packaging/build-appimage.sh
```

Os dois comandos gravam os pacotes em `dist/`.

## Executar

```sh
blood check
blood test
blood build -o bloodfy
./bloodfy
```

É preciso ter Blood 0.0.23, GTK 4.20 ou superior, GLib/GIO, GdkPixbuf, Cairo, Pango, TagLib 2.x com a API C de propriedades, libmpv e OpenSSL. Para usar o Spotify, instale também curl, tar, xdg-utils e libsecret com um serviço de chaveiro da sessão. O ffmpeg permite extrair capas incorporadas aos arquivos locais.

## Ouvir

- Em **Arquivos locais**, escolha uma pasta ou arquivos de áudio. Clique em uma faixa para tocar. Você pode usar essa parte sem conta e sem rede.
- Para usar a biblioteca do Spotify, abra **Entrar**. Cadastre o retorno `http://127.0.0.1:8989/login` e o acesso à Web API no [painel do Spotify](https://developer.spotify.com/dashboard). Cole o **Client ID** no Bloodfy e autorize no navegador. O fluxo usa PKCE e dispensa o Client Secret.
- Em **Dispositivos**, selecione um aparelho da conta no Spotify Connect ou configure o [Spotify Soloist](https://developer.spotify.com/dashboard/soloist) para ouvir neste computador. A chave pessoal vai no campo protegido do aplicativo. Siga o pareamento selecionando **Bloodfy** na lista de dispositivos do Spotify.
- Abra o painel de letras pelo ícone de legendas. Use um `.lrc` ou `.txt` UTF-8 com o mesmo nome do áudio. Clique em uma linha sincronizada para avançar, use **Navegar** para soltar a rolagem e **Acompanhar** para voltar à posição atual. Os controles ao lado ajustam a letra em passos de 100 ms. O modo de tela cheia fica na página de letras.
- O Bloodfy lê letras locais em `.lrc`, `.txt` ou nas tags do áudio.
- LRC aceita `[offset:100]`, marcas de linha `[00:12.30]` e marcas de palavra `<00:12.30>`. Use `[instrumental:true]` para marcar uma faixa instrumental. O ajuste feito na interface vale para a faixa atual.

O login da biblioteca e o pareamento do dispositivo são separados. O Bloodfy mantém dados próprios nas pastas XDG de configuração, dados e cache. O token de renovação usa o chaveiro do sistema quando disponível. A sessão pode exigir novo login se o chaveiro estiver bloqueado.

## Aparência

Em **Preferências**, escolha uma das oito paletas e ajuste cores, fonte, cantos, bordas, opacidade, densidade e movimento. Aurora e Adaptive usam a capa quando ela oferece uma cor adequada. O tema Frost usa transparência. O efeito final depende do compositor.

Em **Gerenciar temas CSS**, importe um `.css`, instale por URL HTTPS com confirmação ou crie um tema no editor. Use **Acompanhar arquivo** para recarregar uma edição externa válida. Dá para copiar, exportar e excluir temas. CSS de tema usa a sintaxe do GTK, com variáveis de cor a partir do GTK 4.16. O arquivo deve ser autocontido e ter até 128 KiB.

Use **F12** para restaurar a aparência se um CSS tornar os controles ilegíveis. Para iniciar com a camada CSS instalada desativada, feche a instância anterior e execute `./bloodfy --safe-theme`.
