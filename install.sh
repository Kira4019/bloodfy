#!/bin/sh
set -eu

usage() {
    printf 'Uso: %s [--source DIRETÓRIO | --repo DONO/REPOSITÓRIO] [--ref TAG] [--prefix DIRETÓRIO]\n' "$0"
}

source_dir=
repo=
ref=v1.0.0
prefix=${PREFIX:-"$HOME/.local"}
while [ "$#" -gt 0 ]; do
    case "$1" in
        --help|-h) usage; exit 0 ;;
        --source|--repo|--ref|--prefix)
            [ "$#" -ge 2 ] && [ -n "$2" ] || { usage >&2; exit 2; }
            case "$1" in
                --source) source_dir=$2 ;;
                --repo) repo=$2 ;;
                --ref) ref=$2 ;;
                --prefix) prefix=$2 ;;
            esac
            shift 2 ;;
        *) usage >&2; exit 2 ;;
    esac
done

if [ -z "$source_dir" ] && [ -z "$repo" ] && [ -f ./package.blood ] && [ -f ./bloodfy.desktop ]; then
    source_dir=.
fi
if { [ -n "$source_dir" ] && [ -n "$repo" ]; } || { [ -z "$source_dir" ] && [ -z "$repo" ]; }; then
    usage >&2
    exit 2
fi

blood=${BLOOD:-blood}
if ! command -v "$blood" >/dev/null 2>&1 && [ "$blood" = blood ] && [ -x "$HOME/.blood/bin/blood" ]; then
    blood="$HOME/.blood/bin/blood"
fi
if ! "$blood" --version 2>/dev/null | grep -Eq '^blood 0\.0\.23([[:space:]]|$)'; then
    printf '%s\n' 'Instale o Blood 0.0.23 e coloque blood no PATH ou defina BLOOD.' >&2
    exit 1
fi
case "$blood" in /*) ;; */*) blood="$PWD/$blood" ;; esac

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
trap 'exit 1' HUP INT TERM
mkdir "$work/src"
if [ -n "$repo" ]; then
    printf '%s\n' "$repo" | grep -Eq '^[A-Za-z0-9_-]+/[A-Za-z0-9_.-]+$' || { usage >&2; exit 2; }
    printf '%s\n' "$ref" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$' || { usage >&2; exit 2; }
    curl --fail --silent --show-error --location --proto '=https' \
        "https://github.com/$repo/archive/refs/tags/$ref.tar.gz" -o "$work/source.tar.gz"
    tar -xzf "$work/source.tar.gz" --strip-components=1 -C "$work/src"
else
    cp -- "$source_dir"/*.blood "$source_dir/bloodfy.desktop" "$work/src/"
    mkdir -p "$work/src/packaging"
    cp -- "$source_dir/packaging/platform.c" "$source_dir/packaging/stage.c" "$work/src/packaging/"
fi

if ! (cd "$work/src" && "$blood" check && "$blood" test && "$blood" build -o "$work/bloodfy"); then
    printf '%s\n' 'Falha na compilação. Confira o compilador e as bibliotecas de desenvolvimento indicadas no README.' >&2
    exit 1
fi

install -Dm755 "$work/bloodfy" "$prefix/bin/bloodfy"
install -Dm644 "$work/src/bloodfy.desktop" "$prefix/share/applications/bloodfy.desktop"
printf 'Bloodfy instalado em %s/bin/bloodfy\n' "$prefix"
