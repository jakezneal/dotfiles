#!/usr/bin/env bash
# Package definitions

# Required formulae
REQUIRED_FORMULAE=(
    dockutil
)

# Selectable formulae
FORMULAE=(
    composer
    fnm
    git
    mysql
    openssl
    python3
    shellcheck
    shfmt
    starship
    wget
)

# Selectable casks
CASKS=(
    1password
    claude
    figma
    flux-app
    ghostty
    github
    jordanbaird-ice
    keka
    logi-options+
    notion-calendar
    orbstack
    postman
    raycast
    slack
    spotify
    superwhisper
    tableplus
    unifi-identify-endpoint
    visual-studio-code
    whatsapp
    zen
    zoom
)

###############################################################################
# Cask group options
###############################################################################
# Either/or groups are currently unused (see README for how to add one)
CASK_GROUP_NAMES=()
