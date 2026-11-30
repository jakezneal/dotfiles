#!/usr/bin/env bash
# Symlink everything in dots/ to its destination (see dest_for below).
# Sourced by install.sh, or run directly:  bash ~/dotfiles/scripts/symlinks.sh
# Existing real files are moved to ~/.dotfiles-backup/<timestamp>/ rather than overwritten.

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# Where each item in dots/ lives. Anything not listed goes in $HOME.
# (ZDOTDIR is set to ~/.config/zsh by dots/.zshenv.)
dest_for() {
    case "$1" in
        .zshrc | .exports | .aliases | .zsh.d | z.sh) echo "$HOME/.config/zsh/$1" ;;
        .gitconfig) echo "$HOME/.config/git/config" ;;
        *) echo "$HOME/$1" ;;
    esac
}

backup() {
    mkdir -p "$backup_dir"
    mv -v "$1" "$backup_dir/"
}

shopt -s dotglob nullglob
for src in "$DOTFILES_DIR"/dots/*; do
    name="$(basename "$src")"
    [[ "$name" == ".DS_Store" ]] && continue
    dest="$(dest_for "$name")"
    legacy="$HOME/$name"

    # Item has moved out of $HOME: remove our old link, or back up a real file
    if [[ "$dest" != "$legacy" ]]; then
        if [[ -L "$legacy" && "$(readlink "$legacy")" == "$DOTFILES_DIR"/dots/* ]]; then
            rm -v "$legacy"
        elif [[ -e "$legacy" || -L "$legacy" ]]; then
            backup "$legacy"
        fi
    fi

    mkdir -p "$(dirname "$dest")"
    if [[ -e "$dest" && ! -L "$dest" ]]; then
        backup "$dest"
    fi
    # -n stops ln descending into an existing directory symlink on re-runs
    ln -sfnv "$src" "$dest"
done
shopt -u dotglob nullglob

# zsh keeps history in $ZDOTDIR, so carry over any existing history
if [[ -f "$HOME/.zsh_history" && ! -e "$HOME/.config/zsh/.zsh_history" ]]; then
    cp -p "$HOME/.zsh_history" "$HOME/.config/zsh/.zsh_history"
    echo "Copied ~/.zsh_history to ~/.config/zsh/ (original left in place)"
fi

# Remove stale links to files that no longer exist in dots/
for old in .functions .extra .gitignore; do
    target="$HOME/$old"
    [[ -L "$target" ]] || continue
    [[ "$(readlink "$target")" == "$DOTFILES_DIR"/dots/* ]] || continue
    [[ -e "$DOTFILES_DIR/dots/$old" ]] && continue
    rm -v "$target"
done
