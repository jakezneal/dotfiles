# Mosh to Jarvis (a "Host jarvis" entry in ~/.ssh/config) and attach to a per-project
# tmux session that uses the matching Claude account, or open the folder in VS Code.
# Usage: jarvis <client> [repo[/subfolder...]] [--session <name> | --code [--profile <name>]]
# Each path gets its own session, so a repo can have one at its root and others in subfolders.
# --session adds a name to the session's, for a second session in the same folder.
#   jarvis personal dotfiles          ~/Code/personal/dotfiles, "personal" account
#   jarvis google site                ~/Code/clients/google/site, "google" account
#   jarvis google site/web            ~/Code/clients/google/site/web, "google" account
#   jarvis personal dotfiles --session roles   a separate "personal/dotfiles-roles" session in the same folder
#   jarvis personal dotfiles --code   open ~/Code/personal/dotfiles in VS Code over Remote-SSH
#   jarvis personal dotfiles --code --profile Terraform   ...using the "Terraform" VS Code profile
jarvis() {
    local usage="Usage: jarvis <client> [repo[/subfolder...]] [--session <name> | --code [--profile <name>]]"
    local -a code profile session_opt
    if ! zparseopts -D -E -F -- -code=code -profile:=profile -session:=session_opt 2>/dev/null; then
        echo "$usage"
        return 1
    fi
    # Accept both "--profile name" and "--profile=name"
    local vscode_profile="${profile[-1]#=}" name="${session_opt[-1]#=}"

    if [[ $# -lt 1 || $# -gt 2 ]]; then
        echo "$usage"
        return 1
    fi

    if [[ -n "$profile" && -z "$code" ]]; then
        echo "⚠️ --profile only applies with --code"
        return 1
    fi

    if [[ -n "$profile" && -z "$vscode_profile" ]]; then
        echo "⚠️ --profile needs a VS Code profile name"
        return 1
    fi

    if [[ -n "$session_opt" && -n "$code" ]]; then
        echo "⚠️ --session doesn't apply with --code"
        return 1
    fi

    if [[ -n "$session_opt" && -z "$name" ]]; then
        echo "⚠️ --session needs a session name"
        return 1
    fi

    local client="$1" repo="${2%/}"
    local part parts=("$client")
    [[ $# -eq 2 ]] && parts+=("${(@s:/:)repo}")
    [[ -n "$name" ]] && parts+=("$name")
    for part in "${parts[@]}"; do
        if [[ ! "$part" =~ '^[A-Za-z0-9_.-]+$' || "$part" == (.|..) ]]; then
            echo "⚠️ Invalid name '$part' (use letters, numbers, ., - and _)"
            return 1
        fi
    done

    if [[ -n "$code" ]]; then
        _jarvis_code "$client" "$repo" "$vscode_profile"
        return
    fi

    if ! command -v mosh >/dev/null 2>&1; then
        echo "⚠️ mosh is not installed (brew install mosh)"
        return 1
    fi

    # Mosh starts the server over non-interactive ssh, which has a minimal PATH on macOS,
    # so add the Homebrew locations (single quotes: $PATH must expand on the remote side)
    local server='env PATH=/usr/local/bin:/opt/homebrew/bin:$PATH mosh-server'
    local remote='source "$ZDOTDIR/.zsh.d/jarvis.zsh" && _jarvis_attach "$@"'

    # The session is named after the folder, with any --session name appended
    local session="$client${repo:+/$repo}${name:+-$name}"

    echo "🔌 Connecting to Jarvis [$client${repo:+/$repo}${name:+ as $name}] via Mosh..."
    command mosh --server="$server" jarvis -- zsh -c "$remote" jarvis "$session" "$client" ${repo:+"$repo"}
}

# Opens the project folder on Jarvis in VS Code (Remote-SSH)
_jarvis_code() {
    local client="$1" repo="$2" vscode_profile="$3"

    if ! command -v code >/dev/null 2>&1; then
        echo "⚠️ The VS Code CLI is not installed (Command Palette: Shell Command: Install 'code' command in PATH)"
        return 1
    fi

    local dir=~/Code/clients/$client
    [[ "$client" == personal ]] && dir=~/Code/personal
    [[ -n "$repo" ]] && dir="$dir/$repo"

    local -a args=(--remote ssh-remote+jarvis)
    [[ -n "$vscode_profile" ]] && args+=(--profile "$vscode_profile")

    echo "🧑‍💻 Opening Jarvis [$client${repo:+/$repo}] in VS Code${vscode_profile:+ (profile: $vscode_profile)}..."
    command code "${args[@]}" "$dir"
}

# Runs on Jarvis. Attaches to the project's tmux session, or creates it in the directory
# it was last in. Mosh can't forward environment variables (ssh SetEnv), so the Claude
# account is set on the session here.
_jarvis_attach() {
    local key="$1" client="$2" repo="$3"
    local root="$HOME/Code/clients/$client"
    [[ "$client" == personal ]] && root="$HOME/Code/personal"
    [[ -n "$repo" ]] && root="$root/$repo"
    local account="$HOME/.claude/accounts/$client"

    if [[ ! -d "$root" ]]; then
        _jarvis_fail "Folder $root not found on Jarvis"
        return 1
    fi

    if [[ ! -d "$account" ]]; then
        _jarvis_fail "Claude account $account not found on Jarvis"
        return 1
    fi

    # tmux doesn't allow '.' in session names
    local session="${key//./_}"

    local dir="$root" saved=""
    local state="${XDG_STATE_HOME:-$HOME/.local/state}/jarvis/${session//\//:}"
    [[ -r "$state" ]] && saved="$(<"$state")"
    [[ -n "$saved" && -d "$saved" ]] && dir="$saved"

    # -c and -e only apply when the session is created; an existing one is left as it is
    exec tmux new-session -A -s "$session" -c "$dir" \
        -e "CLAUDE_CONFIG_DIR=$account" -e "JARVIS_SESSION=$session"
}

# Mosh clears the screen when the remote command exits, so wait before closing
_jarvis_fail() {
    echo "⚠️ $1"
    read -r "?Press Enter to close..."
}

# Inside a jarvis session, remember the current directory so that the session starts
# there again after it has been exited (or Jarvis has rebooted)
if [[ -o interactive && -n "$JARVIS_SESSION" ]]; then
    _jarvis_save_dir() {
        (( ZSH_SUBSHELL )) && return
        local state="${XDG_STATE_HOME:-$HOME/.local/state}/jarvis/${JARVIS_SESSION//\//:}"
        mkdir -p "${state:h}" && print -r -- "$PWD" >| "$state"
    }
    autoload -Uz add-zsh-hook
    # preexec makes the pane you last ran a command in win over one you cd'd in earlier
    add-zsh-hook chpwd _jarvis_save_dir
    add-zsh-hook preexec _jarvis_save_dir
    add-zsh-hook zshexit _jarvis_save_dir
fi
