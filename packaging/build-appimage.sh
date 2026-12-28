#!/bin/sh
set -eu

: "${LINUXDEPLOY:?Defina LINUXDEPLOY com o caminho absoluto do linuxdeploy}"
: "${APPIMAGETOOL:?Defina APPIMAGETOOL com o caminho absoluto do appimagetool}"
cd "$(dirname "$0")/.."

output=${1:-"$PWD/dist"}
mkdir -p "$output"
output=$(cd "$output" && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
trap 'exit 1' HUP INT TERM

version=$(sed -nE 's/^    version: "([^"]+)".*/\1/p' package.blood)
arch=$(uname -m)
appdir="$work/Bloodfy.AppDir"
mkdir -p "$appdir"
"${BLOOD:-blood}" build -o "$work/bloodfy"
sed 's/^Icon=.*/Icon=bloodfy/' bloodfy.desktop > "$work/bloodfy.desktop"

# Keep the tools runnable on systems without FUSE.
export APPIMAGE_EXTRACT_AND_RUN=1
"$LINUXDEPLOY" --appdir "$appdir" --executable "$work/bloodfy" \
    --desktop-file "$work/bloodfy.desktop" --icon-file "$PWD/packaging/bloodfy.png"
ARCH="$arch" "$APPIMAGETOOL" "$appdir" "$output/Bloodfy-${version}-${arch}.AppImage"
