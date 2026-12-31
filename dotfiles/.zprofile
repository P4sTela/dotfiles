eval "$(/opt/homebrew/bin/brew shellenv)"

typeset -U path PATH
path=("$HOME/.bun/bin" "$HOME/.local/bin" "/etc/profiles/per-user/p4stela/bin" "/run/current-system/sw/bin" "/nix/var/nix/profiles/default/bin" $path)
export PATH
