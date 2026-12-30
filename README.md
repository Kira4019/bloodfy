# Bloodfy

Player independente para Linux e Windows escrito em Blood. A versão para macOS está prevista. A janela GTK 4, a biblioteca, a fila e os controles de mídia pertencem ao próprio Bloodfy. O áudio local usa libmpv e os metadados usam TagLib. Não é necessário instalar ou abrir o Spotifast.

![Bloodfy no primeiro uso, reproduzindo Aura](docs/screenshots/bloodfy-primeiro-uso.png)

[Captura da medição em reprodução local no Wayland](docs/screenshots/bloodfy-desempenho.png).

## Instalação

Os pacotes estão na [release v1.0.0](https://github.com/Kira4019/bloodfy/releases/tag/v1.0.0). Todos os pacotes binários são para processadores Intel e AMD de 64 bits.

### Arch Linux

Atualize o sistema e instale o [pacote do pacman](https://github.com/Kira4019/bloodfy/releases/download/v1.0.0/bloodfy-1.0.0-1-x86_64.pkg.tar.zst) a partir da pasta de downloads.

```sh
sudo pacman -Syu
sudo pacman -U ./bloodfy-1.0.0-1-x86_64.pkg.tar.zst
```

Abra **Bloodfy** no menu ou rode `bloodfy`.

### Linux com AppImage

O instalador funciona por usuário em distribuições x86_64 com glibc 2.43 ou superior. Ele baixa e verifica a AppImage, instala em `${XDG_DATA_HOME:-~/.local/share}/bloodfy` e adiciona o Bloodfy ao menu. A opção do menu extrai a imagem ao iniciar, inclusive em sistemas sem FUSE.

```sh
curl -fsSLo install-bloodfy-linux.sh https://github.com/Kira4019/bloodfy/releases/download/v1.0.0/install-bloodfy-linux.sh
sh install-bloodfy-linux.sh
```

Para usar de forma portátil, baixe a [AppImage](https://github.com/Kira4019/bloodfy/releases/download/v1.0.0/Bloodfy-1.0.0-x86_64.AppImage) e execute:

```sh
chmod +x Bloodfy-1.0.0-x86_64.AppImage
APPIMAGE_EXTRACT_AND_RUN=1 ./Bloodfy-1.0.0-x86_64.AppImage
```

### Ubuntu 26.04

Baixe o [pacote .deb](https://github.com/Kira4019/bloodfy/releases/download/v1.0.0/bloodfy_1.0.0_amd64.deb) e, na pasta de downloads, execute:

```sh
sudo apt install ./bloodfy_1.0.0_amd64.deb
```

Abra **Bloodfy** no menu ou rode `bloodfy`.

### Windows x64 nativo

Baixe o [instalador do Bloodfy para Windows x64](https://github.com/Kira4019/bloodfy/releases/download/v1.0.0/Bloodfy-1.0.0-Setup-x64.exe), execute o arquivo `Bloodfy-1.0.0-Setup-x64.exe` e abra **Bloodfy** pelo menu Iniciar. O instalador inclui as DLLs e as fontes DejaVu.

A instalação e a abertura com texto legível foram verificadas no Wine. A reprodução e o login do Spotify ainda precisam de validação em Windows real.

### Windows via WSL 2

O Bloodfy usa Ubuntu 26.04 e WSLg para abrir a janela no Windows 11 ou no Windows 10 21H2 ou posterior, em um computador x64. Abra o PowerShell como administrador e instale o Ubuntu se ele ainda não estiver configurado. Reinicie o Windows se solicitado e abra o Ubuntu uma vez para criar seu usuário. [Documentação do Ubuntu para WSL](https://ubuntu.com/wsl/docs/stable/howto/install-ubuntu-wsl2/)

```powershell
wsl --install -d Ubuntu-26.04
```

Depois, no PowerShell normal, baixe e execute o instalador:

```powershell
Invoke-WebRequest -UseBasicParsing https://github.com/Kira4019/bloodfy/releases/download/v1.0.0/install-bloodfy-windows.ps1 -OutFile install-bloodfy-windows.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\install-bloodfy-windows.ps1
```

O script instala o pacote dentro do Ubuntu. Abra **Bloodfy** pelo menu Iniciar ou rode `wsl.exe -d Ubuntu-26.04 --exec bloodfy`. No seletor do Bloodfy, os arquivos do disco C ficam em `/mnt/c`. Recursos como o login do Spotify e o chaveiro dependem da configuração da sessão Linux no WSL.

### Compilar pelo terminal

Com o Blood 0.0.23 e as bibliotecas de desenvolvimento instalados, execute:

```sh
curl -fsSLo install-bloodfy.sh https://raw.githubusercontent.com/Kira4019/bloodfy/v1.0.0/install.sh
sh install-bloodfy.sh --repo Kira4019/bloodfy --ref v1.0.0
```

Se você já baixou o código-fonte, execute `sh ./install.sh` na pasta do projeto. O instalador roda os testes e instala em `~/.local`. Para mudar o destino, use `--prefix DIRETÓRIO`. A sessão gráfica precisa ter o diretório `bin` do prefixo no PATH.

No Ubuntu 26.04, instale as bibliotecas de desenvolvimento com:

```sh
sudo apt install build-essential clang lld pkg-config libgtk-4-dev libtag1-dev libmpv-dev libssl-dev
```

## Gerar pacotes

No Arch Linux, com `base-devel` e o Blood 0.0.23 no PATH, execute `makepkg -s` a partir de `packaging/arch`.

Para o `.deb` e a AppImage, use um ambiente Ubuntu 26.04 amd64 com o Blood 0.0.23 e as dependências de compilação acima. Para o `.deb`, instale também `dpkg-dev`. Para a AppImage, baixe [linuxdeploy](https://github.com/linuxdeploy/linuxdeploy/releases) e [appimagetool](https://github.com/AppImage/appimagetool/releases).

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
- Para uma faixa local ou do Spotify com título e artista e sem letra disponível, clique em **Buscar letra no LRCLIB**. Em **Preferências**, você pode ativar a busca automática separadamente para arquivos locais e faixas do Spotify. As duas opções enviam apenas título e artista ao [LRCLIB](https://lrclib.net/docs). Álbum e duração servem para conferir o resultado no aparelho. As letras retornadas ficam em memória durante a faixa.
- LRC aceita `[offset:100]`, marcas de linha `[00:12.30]` e marcas de palavra `<00:12.30>`. Use `[instrumental:true]` para marcar uma faixa instrumental. O ajuste feito na interface vale para a faixa atual.

O login da biblioteca e o pareamento do dispositivo são separados. O Bloodfy mantém dados próprios nas pastas XDG de configuração, dados e cache. O token de renovação usa o chaveiro do sistema quando disponível. A sessão pode exigir novo login se o chaveiro estiver bloqueado.

## Aparência

Use **F11** ou o botão de tela cheia do player para acompanhar as letras. LRC sincroniza as linhas e, quando há marcas extras, as palavras. Letras em texto simples podem ser roladas. Faixas sem letra mostram a capa e as informações da música.

Mexa o ponteiro ou pressione uma tecla para mostrar o transporte. Aproxime o ponteiro do centro da borda esquerda para abrir o volume. Use a roda, arraste a barra ou pressione **V** para ajustá-la pelo teclado. **Ctrl+M** silencia ou restaura o som. **Esc** ou **F11** volta à janela normal.

Em **Preferências**, personalize os botões do player e abra o miniplayer.

Em **Preferências**, escolha uma das oito paletas e ajuste cores, fonte, cantos, bordas, opacidade, densidade e movimento. Aurora e Adaptive usam a capa quando ela oferece uma cor adequada. O tema Frost usa transparência. O efeito final depende do compositor.

Em **Gerenciar temas CSS**, importe um `.css`, instale por URL HTTPS com confirmação ou crie um tema no editor. Use **Acompanhar arquivo** para recarregar uma edição externa válida. Dá para copiar, exportar e excluir temas. CSS de tema usa a sintaxe do GTK, com variáveis de cor a partir do GTK 4.16. O arquivo deve ser autocontido e ter até 128 KiB.

Use **F12** para restaurar a aparência se um CSS tornar os controles ilegíveis. Para iniciar com a camada CSS instalada desativada, feche a instância anterior e execute `./bloodfy --safe-theme`.
