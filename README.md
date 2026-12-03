# dotfiles

## Installation

Interactive setup (prompts for each step):

```
./scripts/install.sh
```

Non-interactive (installs everything, no prompts):

```
./scripts/install.sh --non-interactive
```

Link the dotfiles only (no packages, macOS defaults or Dock changes). Existing real files are
backed up to `~/.dotfiles-backup/` first. Expects the repo at `~/dotfiles`:

```
bash ~/dotfiles/scripts/symlinks.sh
```

## Development

```
make hooks   # one-off: run the lint checks before every commit
make lint    # shellcheck + shfmt + zsh syntax checks
make format  # apply shfmt formatting
```

Machine-specific or experimental shell settings go in `~/.zshrc.local`, and machine-specific Git
settings in `~/.config/git/config.local` (neither is tracked).

## Adding an either/or cask group

To add a mutually exclusive set of casks (e.g. Docker Desktop vs OrbStack), edit `scripts/packages.sh`:

1. Add the group name to `CASK_GROUP_NAMES`
2. Define `CASK_GROUP_<NAME>_LABEL` (display header)
3. Define `CASK_GROUP_<NAME>_OPTIONS` as `"brew-name:Display Name"` entries

```bash
CASK_GROUP_NAMES=(CONTAINER EDITOR)

CASK_GROUP_EDITOR_LABEL="Code Editor"
CASK_GROUP_EDITOR_OPTIONS=(
    "visual-studio-code:Visual Studio Code"
    "cursor:Cursor"
)
```

# License

What license!? [WTFPL](http://www.wtfpl.net).
