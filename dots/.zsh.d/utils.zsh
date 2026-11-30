# Make a directory (and parents) and cd into it
mk() {
    mkdir -p "$@" && cd "$@"
}
