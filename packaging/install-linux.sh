#!/bin/sh
set -eu

version=1.0.0
asset="Bloodfy-$version-x86_64.AppImage"
release="https://github.com/Kira4019/bloodfy/releases/download/v$version"
data=${XDG_DATA_HOME:-"$HOME/.local/share"}
image="$data/bloodfy/$asset"

if [ "$(uname -s)" != Linux ] || [ "$(uname -m)" != x86_64 ]; then
    printf '%s\n' 'Este instalador requer Linux x86_64.' >&2
    exit 1
fi

if ! getconf GNU_LIBC_VERSION 2>/dev/null | awk '$1 == "glibc" { split($2, v, "."); ok = v[1] > 2 || (v[1] == 2 && v[2] >= 43) } END { exit !ok }'; then
    printf '%s\n' 'Este pacote requer glibc 2.43 ou superior. Use o instalador de compilação em outras distribuições compatíveis.' >&2
    exit 1
fi

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
trap 'exit 1' HUP INT TERM
for file in "$asset" SHA256SUMS; do
    curl -fsSL --proto '=https' --retry 2 "$release/$file" -o "$work/$file"
done
(cd "$work" && awk -v asset="$asset" '$2 == asset' SHA256SUMS | sha256sum -c -)

# Desktop entry strings apply separate escaping before Exec tokenization.
launcher=$(printf '%s' "$image" | sed -e 's/\\/\\\\\\\\/g' -e 's/["`$]/\\\\&/g' -e 's/%/%%/g')
mkdir -p "$data/bloodfy" "$data/applications"
install -m755 "$work/$asset" "$image"
cat > "$data/applications/bloodfy-appimage.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Bloodfy
GenericName=Player de música
Exec=env APPIMAGE_EXTRACT_AND_RUN=1 "$launcher" %u
Icon=audio-x-generic
Terminal=false
Categories=AudioVideo;Audio;Player;
MimeType=audio/mpeg;audio/flac;audio/ogg;audio/x-wav;audio/mp4;x-scheme-handler/spotify;
DESKTOP
printf 'Bloodfy instalado. Abra Bloodfy no menu de aplicativos.\n'
