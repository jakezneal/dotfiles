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
