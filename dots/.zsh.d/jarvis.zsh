# Mosh to Jarvis using a named profile (a "Host jarvis-<name>" entry in ~/.ssh/config).
# Usage: jarvis [<name> | --client <name>] [remote command...]
jarvis() {
    local client=""
    local args=()

    local profiles=()
    if [[ -f "$HOME/.ssh/config" ]]; then
        profiles=(${(f)"$(awk '$1 == "Host" { for (i = 2; i <= NF; i++) if ($i ~ /^jarvis-/ && $i !~ /[*?!]/) print substr($i, 8) }' "$HOME/.ssh/config")"})
    fi

    if [[ ${#profiles[@]} -eq 0 ]]; then
        echo "⚠️ No 'Host jarvis-<name>' entries found in ~/.ssh/config"
        return 1
    fi

    if [[ $# -gt 0 && -n "${profiles[(r)$1]}" ]]; then
        client="$1"
        shift
    fi

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --client)   client="$2"; shift 2 ;;
            --client=*) client="${1#*=}"; shift ;;
            *)          args+=("$1"); shift ;;
        esac
    done

    if [[ -z "$client" ]]; then
        echo "Select Jarvis profile:"
        select choice in "${profiles[@]}"; do
            [[ -n "$choice" ]] && client="$choice" && break
        done
    fi

    if [[ -z "${profiles[(r)$client]}" ]]; then
        echo "⚠️ Profile '$client' (Host jarvis-$client) not found in ~/.ssh/config"
        return 1
    fi

    if ! command -v mosh >/dev/null 2>&1; then
        echo "⚠️ mosh is not installed (brew install mosh)"
        return 1
    fi

    echo "🔌 Connecting to Jarvis [$client] via Mosh..."
    if [[ ${#args[@]} -gt 0 ]]; then
        command mosh "jarvis-$client" -- "${args[@]}"
    else
        command mosh "jarvis-$client"
    fi
}
