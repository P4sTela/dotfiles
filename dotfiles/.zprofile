eval "$(/opt/homebrew/bin/brew shellenv)"

typeset -U path PATH
path=("$HOME/.bun/bin" "$HOME/.local/bin" $path)
export PATH
