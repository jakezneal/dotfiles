#!/usr/bin/env bash
# Symlink everything in dots/ into $HOME (files and directories, including dotfiles).
# Sourced by install.sh, or run directly:  bash ~/dotfiles/scripts/symlinks.sh
# Existing real files are moved to ~/.dotfiles-backup/<timestamp>/ rather than overwritten.

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
backup_dir="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

shopt -s dotglob nullglob
for src in "$DOTFILES_DIR"/dots/*; do
    name="$(basename "$src")"
    [[ "$name" == ".DS_Store" ]] && continue
    dest="$HOME/$name"
    if [[ -e "$dest" && ! -L "$dest" ]]; then
        mkdir -p "$backup_dir"
        mv -v "$dest" "$backup_dir/"
    fi
    # -n stops ln descending into an existing directory symlink on re-runs
    ln -sfnv "$src" "$HOME/"
done
shopt -u dotglob nullglob

# Remove stale links to files that no longer exist in dots/
for old in .functions .extra .gitignore; do
    target="$HOME/$old"
    [[ -L "$target" ]] || continue
    [[ "$(readlink "$target")" == "$DOTFILES_DIR"/dots/* ]] || continue
    [[ -e "$DOTFILES_DIR/dots/$old" ]] && continue
    rm -v "$target"
done
