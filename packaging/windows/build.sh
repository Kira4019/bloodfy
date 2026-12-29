#!/bin/sh
set -eu

: "${BLOOD_WINDOWS_SDK:?Set this to the xwin splat output directory}"
: "${BLOOD_WINDOWS_UCRT:?Set this to the root of MSYS2 ucrt64}"
: "${WINEPREFIX:?Set a Wine prefix for the NSIS build}"
export BLOOD_WINDOWS_SDK WINEPREFIX
cd "$(dirname "$0")/../.."

output=${1:-"$PWD/dist"}
mkdir -p "$output"
output=$(cd "$output" && pwd)
work=$(mktemp -d "$output/.windows-build.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 1' HUP INT TERM

bin="$BLOOD_WINDOWS_UCRT/bin"
payload="$work/app"
font_dir=${BLOODFY_DEJAVU_DIR:-/usr/share/fonts/TTF}
font_license=${BLOODFY_DEJAVU_LICENSE:-/usr/share/licenses/ttf-dejavu/LICENSE}
mkdir -p "$payload/share/glib-2.0/schemas" "$payload/share/fonts" "$payload/etc/fonts"
install -m644 packaging/windows/fonts.conf "$payload/etc/fonts/"
install -m644 "$font_dir"/DejaVuSans.ttf "$font_dir"/DejaVuSans-Bold.ttf \
    "$font_dir"/DejaVuSansMono.ttf "$font_dir"/DejaVuSerif.ttf "$payload/share/fonts/"
install -Dm644 "$font_license" "$payload/share/licenses/Bloodfy-DejaVu/LICENSE"
python3 packaging/windows/runtime.py link "$bin" packaging/windows/lib
compiler="$PWD/packaging/windows/sdk-clang.sh"
BLOOD_CC="$compiler" BLOOD_RELEASE_CC="$compiler" "${BLOOD:-blood}" build \
    --target x86_64-pc-windows-msvc --opt 0 -o "$payload/Bloodfy.exe"
install -m755 "$bin/ffmpeg.exe" "$payload/"
python3 packaging/windows/runtime.py bundle "$bin" "$payload"
cp -R "$BLOOD_WINDOWS_UCRT/share/icons" "$payload/share/"
cp -R "$BLOOD_WINDOWS_UCRT/share/licenses" "$payload/share/"
cp "$BLOOD_WINDOWS_UCRT/share/glib-2.0/schemas/"*.xml "$payload/share/glib-2.0/schemas/"
glib-compile-schemas "$payload/share/glib-2.0/schemas"

version=$(sed -nE 's/^    version: "([^"]+)".*/\1/p' package.blood)
installer="Bloodfy-$version-Setup-x64.exe"
wine "$bin/makensis.exe" "/DPAYLOAD=$(winepath -w "$payload")" \
    "/DOUTPUT=$(winepath -w "$work/$installer")" "$(winepath -w "$PWD/packaging/windows/installer.nsi")"
mv "$work/$installer" "$output/"
printf '%s\n' "$output/$installer"
