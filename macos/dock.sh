#!/usr/bin/env bash

###############################################################################
# App groups
###############################################################################
productivity=(
    "Mail"
    "Notion Calendar"
    "Slack"
    "Claude"
)

misc=(
    "Zen"
    "Spotify"
)

design=(
    "Figma"
)

development=(
    "Visual Studio Code"
    "Ghostty"
    "GitHub Desktop"
    "TablePlus"
    "Postman"
    "OrbStack"
)

DOCK_GROUPS=("productivity" "misc" "design" "development")

###############################################################################
# Build Dock
###############################################################################
dockutil --no-restart --remove all

group_count=${#DOCK_GROUPS[@]}
group_idx=0

for group_name in "${DOCK_GROUPS[@]}"; do
    group_idx=$((group_idx + 1))
    group_added=0
    group_last=""
    eval 'apps=("${'"$group_name"'[@]}")'

    # shellcheck disable=SC2154
    for app in "${apps[@]}"; do
        app_path=""
        for dir in /Applications /System/Applications; do
            [[ -d "${dir}/${app}.app" ]] && app_path="${dir}/${app}.app" && break
        done
        if [[ -n "$app_path" ]]; then
            dockutil --no-restart --add "$app_path"
            group_added=1
            group_last="$app"
        fi
    done

    # Add a spacer after this group (skip the last group)
    if [[ "$group_added" -eq 1 && "$group_idx" -lt "$group_count" ]]; then
        dockutil --no-restart --add '' --type spacer --section apps --after "$group_last"
    fi
done

killall Dock
