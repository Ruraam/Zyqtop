#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PREFIX=${PREFIX:-/usr/local}
DESTDIR=${DESTDIR:-}

case "$PREFIX" in
    /*) ;;
    *)
        echo "install.sh: PREFIX doit être un chemin absolu." >&2
        exit 2
        ;;
esac

if [ ! -f "$ROOT/bin/zyqtop" ] || [ ! -f "$ROOT/src/zyqtop.zyq" ]; then
    echo "install.sh: lancez ce script depuis une copie complète du dépôt ZYQTOP." >&2
    exit 1
fi

install -d "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/lib/zyqtop"
install -m 755 "$ROOT/bin/zyqtop" "$DESTDIR$PREFIX/bin/zyqtop"
install -m 644 "$ROOT/src/zyqtop.zyq" "$DESTDIR$PREFIX/lib/zyqtop/zyqtop.zyq"

printf 'ZYQTOP installé dans %s\n' "$DESTDIR$PREFIX"
printf 'Commande : zyqtop\n'
