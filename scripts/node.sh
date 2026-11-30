#!/usr/bin/env bash
# Install the latest LTS Node via fnm and enable Corepack (provides pnpm/yarn,
# pinned per project by the "packageManager" field in package.json).
# Skipped when fnm is not installed. Safe to re-run.

# shellcheck source=lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

if ! command -v fnm >/dev/null 2>&1 && [[ "${DRY_RUN:-0}" -ne 1 ]]; then
    echo "fnm not found, skipping Node setup."
    # shellcheck disable=SC2317  # fallback for when executed rather than sourced
    return 0 2>/dev/null || exit 0
fi

run fnm install --lts
run fnm default lts-latest
# Corepack shims are created in the active Node's bin directory, so this must
# be repeated for each Node version you install (fnm exec --using=<v> corepack enable).
run fnm exec --using=lts-latest corepack enable
