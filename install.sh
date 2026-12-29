#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PREFIX=${PREFIX:-"$HOME/.local"}
DESTDIR=${DESTDIR:-}
ZYQ_INSTALLER_URL="https://raw.githubusercontent.com/Ruraam/Zyq/5ce0a2bb685dedafed2eee3f291d9fac5690042a/install.sh"

case "$PREFIX" in
    /*) ;;
    *) echo "install.sh: PREFIX doit être un chemin absolu." >&2; exit 2 ;;
esac
if [ ! -f "$ROOT/bin/zyqtop" ] || [ ! -f "$ROOT/src/zyqtop.zyq" ]; then
    echo "install.sh: lancez ce script depuis une copie complète du dépôt ZYQTOP." >&2
    exit 1
fi

if ! command -v zyq >/dev/null 2>&1; then
    if [ -n "$DESTDIR" ]; then
        echo "install.sh: Zyq doit être disponible dans PATH pour une installation DESTDIR." >&2
        exit 1
    fi
    echo "==> Zyq absent: installation du binaire officiel"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$ZYQ_INSTALLER_URL" | PREFIX="$PREFIX" sh
    elif command -v wget >/dev/null 2>&1; then
        wget -qO- "$ZYQ_INSTALLER_URL" | PREFIX="$PREFIX" sh
    else
        echo "install.sh: curl ou wget est nécessaire pour installer Zyq." >&2
        exit 1
    fi
fi

PATH="$PREFIX/bin:$PATH"
export PATH
if ! command -v zyq >/dev/null 2>&1; then
    echo "install.sh: Zyq n'est pas accessible après installation." >&2
    exit 1
fi

install -d "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/lib/zyqtop"
install -m 755 "$ROOT/bin/zyqtop" "$DESTDIR$PREFIX/bin/zyqtop"
install -m 644 "$ROOT/src/zyqtop.zyq" "$DESTDIR$PREFIX/lib/zyqtop/zyqtop.zyq"

if [ -z "$DESTDIR" ] && [ "$PREFIX" = "$HOME/.local" ]; then
    add_path_block() {
        file=$1
        if ! grep -Fq '# >>> zyq PATH >>>' "$file" 2>/dev/null; then
            cat >> "$file" <<'PATH_BLOCK'

# >>> zyq PATH >>>
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
# <<< zyq PATH <<<
PATH_BLOCK
        fi
    }
    shell_name=${SHELL##*/}
    case "$shell_name" in
        bash)
            if [ -f "$HOME/.bash_profile" ]; then add_path_block "$HOME/.bash_profile"; else add_path_block "$HOME/.profile"; fi
            add_path_block "$HOME/.bashrc"
            ;;
        zsh) add_path_block "$HOME/.zprofile"; add_path_block "$HOME/.zshrc" ;;
        fish)
            fish_dir="$HOME/.config/fish/conf.d"
            mkdir -p "$fish_dir"
            fish_file="$fish_dir/zyq-path.fish"
            if ! grep -Fq 'zyq PATH' "$fish_file" 2>/dev/null; then
                cat >> "$fish_file" <<'FISH_BLOCK'
# zyq PATH
fish_add_path --path "$HOME/.local/bin"
FISH_BLOCK
            fi
            ;;
        *) add_path_block "$HOME/.profile" ;;
    esac
fi

echo "ZYQTOP installé dans $DESTDIR$PREFIX."
echo "Commandes: zyqtop (et zyq)"
if [ -z "$DESTDIR" ] && [ "$PREFIX" = "$HOME/.local" ]; then
    case ":$PATH:" in
        *":$HOME/.local/bin:"*) ;;
        *) echo 'Ouvrez un nouveau terminal, ou exécutez: export PATH="$HOME/.local/bin:$PATH"' ;;
    esac
fi
