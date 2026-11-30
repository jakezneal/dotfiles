# Launch Claude Code with a named account profile.
# Profiles are the directories in ~/.claude/accounts/ (create one to add a profile).
# If CLAUDE_CONFIG_DIR is already set (e.g. by an SSH profile) and no --profile is
# given, that directory is used as is, with no prompt. --profile always overrides it.
# Usage: cl [--profile <name>] [claude args...]
cl() {
    local profile=""
    local args=()

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --profile)   profile="$2"; shift 2 ;;
            --profile=*) profile="${1#*=}"; shift ;;
            *)           args+=("$1"); shift ;;
        esac
    done

    # Already inside a profile (e.g. via SSH): use it without prompting
    if [[ -z "$profile" && -n "$CLAUDE_CONFIG_DIR" && -d "$CLAUDE_CONFIG_DIR" ]]; then
        echo "🚀 Launching Claude [${CLAUDE_CONFIG_DIR:t}]..."
        command claude "${args[@]}"
        return
    fi

    local profiles=("$HOME"/.claude/accounts/*(N/:t))
    if [[ ${#profiles[@]} -eq 0 ]]; then
        echo "⚠️ No profiles found in ~/.claude/accounts"
        return 1
    fi

    if [[ -z "$profile" ]]; then
        echo "Select Claude profile:"
        select choice in "${profiles[@]}"; do
            [[ -n "$choice" ]] && profile="$choice" && break
        done
    fi

    # Only accept a discovered profile name, which also blocks path traversal
    if [[ -z "${profiles[(r)$profile]}" ]]; then
        echo "⚠️ Profile '$profile' not found in ~/.claude/accounts"
        return 1
    fi

    echo "🚀 Launching Claude [$profile]..."
    CLAUDE_CONFIG_DIR="$HOME/.claude/accounts/$profile" command claude "${args[@]}"
}

alias claude="cl"
