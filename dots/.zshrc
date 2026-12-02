# Homebrew environment (Apple Silicon: /opt/homebrew, Intel: /usr/local).
# Cached like starship below; regenerates when the brew binary changes.
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
	[[ -x "$_brew" ]] && break
done
if [[ -x "$_brew" ]]; then
	_brew_cache="${XDG_CACHE_HOME:-$HOME/.cache}/brew-shellenv.zsh"
	if [[ ! -f "$_brew_cache" || "$_brew" -nt "$_brew_cache" ]]; then
		mkdir -p "${_brew_cache%/*}"
		"$_brew" shellenv > "$_brew_cache"
	fi
	source "$_brew_cache"
fi
unset _brew _brew_cache

. "${ZDOTDIR:-$HOME}/z.sh"

for file in "${ZDOTDIR:-$HOME}"/.{exports,aliases}; do
	[ -r "$file" ] && [ -f "$file" ] && source "$file";
done;
unset file;

# Keep PATH free of duplicate entries
typeset -U path

# Starship prompt. Loaded after .exports so ~/.local/bin is on PATH.
# Cache starship init output. Regenerates when the binary changes or the cache is
# missing/empty. Skipped entirely if starship is not installed.
if command -v starship >/dev/null 2>&1; then
	_starship_cache="${XDG_CACHE_HOME:-$HOME/.cache}/starship-init.zsh"
	if [[ ! -s "$_starship_cache" || "$(command -v starship)" -nt "$_starship_cache" ]]; then
		mkdir -p "${_starship_cache%/*}"
		# Write to a temp file first so a failure never leaves an empty cache behind
		if starship init zsh > "$_starship_cache.tmp" && [[ -s "$_starship_cache.tmp" ]]; then
			mv "$_starship_cache.tmp" "$_starship_cache"
		else
			rm -f "$_starship_cache.tmp"
		fi
	fi
	[[ -s "$_starship_cache" ]] && source "$_starship_cache"
	unset _starship_cache
fi

# Topic files (node, claude, jarvis, ...), loaded alphabetically
for file in "${ZDOTDIR:-$HOME}"/.zsh.d/*.zsh(N); do
	source "$file"
done
unset file

# Attach to (or create) the "main" tmux session on remote logins (ssh/mosh), so a
# reconnect drops straight back into the running session. Skipped when already in
# tmux, in IDE terminals, or in non-interactive shells.
if [[ -o interactive && -n "$SSH_CONNECTION" && -z "$TMUX" && "$TERM_PROGRAM" != "vscode" ]] \
	&& command -v tmux >/dev/null 2>&1; then
	exec tmux new-session -A -s main
fi

# Machine-specific or experimental settings (not tracked in this repo)
[ -r ~/.zshrc.local ] && source ~/.zshrc.local
