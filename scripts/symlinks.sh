#!/usr/bin/env bash
# Symlink everything in dots/ into $HOME (files and directories, including dotfiles).
# Sourced by install.sh, which sets DOTFILES_DIR.

shopt -s dotglob nullglob
for src in "$DOTFILES_DIR"/dots/*; do
    case "$(basename "$src")" in
        .DS_Store) continue ;;
    esac
    # -n stops ln descending into an existing directory symlink on re-runs
    ln -sfnv "$src" ~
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
