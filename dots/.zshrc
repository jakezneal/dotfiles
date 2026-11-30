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

# Cache starship init output — only regenerates when the binary changes
_starship_cache="${XDG_CACHE_HOME:-$HOME/.cache}/starship-init.zsh"
if [[ ! -f "$_starship_cache" || "$(command -v starship)" -nt "$_starship_cache" ]]; then
	mkdir -p "${_starship_cache%/*}"
	starship init zsh > "$_starship_cache"
fi
source "$_starship_cache"
unset _starship_cache

. $HOME/z.sh

for file in ~/.{exports,aliases}; do
	[ -r "$file" ] && [ -f "$file" ] && source "$file";
done;
unset file;

# Topic files (node, claude, jarvis, ...), loaded alphabetically
for file in ~/.zsh.d/*.zsh(N); do
	source "$file"
done
unset file

# Machine-specific or experimental settings (not tracked in this repo)
[ -r ~/.zshrc.local ] && source ~/.zshrc.local
