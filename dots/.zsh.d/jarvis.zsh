# Mosh to Jarvis using a named profile (a "Host jarvis-<name>" entry in ~/.ssh/config).
# Attaches to (or creates) the named tmux session on Jarvis, defaulting to "main".
# Usage: jarvis [<name> | --client <name>] [session] [-- remote command...]
jarvis() {
    local client=""
    local session=""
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
            --)         shift; args=("$@"); break ;;
            -*)         echo "⚠️ Unknown option '$1'"; return 1 ;;
            *)
                if [[ -n "$session" ]]; then
                    echo "⚠️ Unexpected argument '$1' (use -- to run a remote command)"
                    return 1
                fi
                session="$1"; shift ;;
        esac
    done

    # Restrict to characters tmux treats literally (no ':' or '.', which are target separators)
    session="${session:-main}"
    if [[ ! "$session" =~ ^[A-Za-z0-9_-]+$ ]]; then
        echo "⚠️ Invalid session name '$session' (use letters, numbers, - and _)"
        return 1
    fi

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

    # Mosh starts the server over non-interactive ssh, which has a minimal PATH on macOS,
    # so add the Homebrew locations (single quotes: $PATH must expand on the remote side)
    local server='env PATH=/usr/local/bin:/opt/homebrew/bin:$PATH mosh-server'

    if [[ ${#args[@]} -gt 0 ]]; then
        echo "🔌 Running on Jarvis [$client] via Mosh..."
        command mosh --server="$server" "jarvis-$client" -- "${args[@]}"
    else
        echo "🔌 Connecting to Jarvis [$client], tmux session '$session', via Mosh..."
        command mosh --server="$server" "jarvis-$client" -- tmux new-session -A -s "$session"
    fi
}
