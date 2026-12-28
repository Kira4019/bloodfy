#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

output=${1:-"$PWD/dist"}
mkdir -p "$output"
output=$(cd "$output" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
trap 'exit 1' HUP INT TERM

version=$(sed -nE 's/^    version: "([^"]+)".*/\1/p' package.blood)
arch=$(dpkg --print-architecture)
mkdir -p "$work/debian" "$work/pkg/DEBIAN"
"${BLOOD:-blood}" build -o "$work/bloodfy"
install -Dm755 "$work/bloodfy" "$work/pkg/usr/bin/bloodfy"
install -Dm644 bloodfy.desktop "$work/pkg/usr/share/applications/bloodfy.desktop"

cat > "$work/debian/control" <<'CONTROL'
Source: bloodfy
Section: sound
Priority: optional
Maintainer: Bloodfy contributors <bloodfy@localhost>

Package: bloodfy
Architecture: any
Description: GTK 4 music player
 Music player for local files and Spotify libraries on Linux.
CONTROL
depends=$(cd "$work" && dpkg-shlibdeps -O pkg/usr/bin/bloodfy)
{
    printf 'Package: bloodfy\n'
    printf 'Version: %s\nArchitecture: %s\n' "$version" "$arch"
    printf 'Section: sound\nPriority: optional\nMaintainer: Bloodfy contributors <bloodfy@localhost>\n'
    printf 'Depends: %s\n' "${depends#shlibs:Depends=}"
    printf 'Recommends: curl, tar, xdg-utils, libsecret-tools, ffmpeg\n'
    sed -n '/^Description:/,$p' "$work/debian/control"
} > "$work/pkg/DEBIAN/control"
dpkg-deb --root-owner-group --build "$work/pkg" "$output/bloodfy_${version}_${arch}.deb"
