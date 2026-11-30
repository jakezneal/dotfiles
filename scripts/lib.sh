#!/usr/bin/env bash
# Shared helpers for the install scripts. Safe to source more than once.

# Run a command, or just print it when DRY_RUN=1
run() {
    if [[ "${DRY_RUN:-0}" -eq 1 ]]; then
        echo "[dry-run] $*"
    else
        "$@"
    fi
}

# Put an existing Homebrew install on PATH for this session (Apple Silicon or Intel).
# Returns 1 if Homebrew is not installed.
load_brew_env() {
    local brew_bin
    for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [[ -x "$brew_bin" ]]; then
            eval "$("$brew_bin" shellenv)"
            return 0
        fi
    done
    return 1
}
