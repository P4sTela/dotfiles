. "$HOME/.cargo/env"

# PATH の前置きは login/non-login で同じ順序になるよう .zshenv と
# .zprofile の両方で適用する（/etc/zprofile の path_helper が
# システムの PATH を組み直すため、片方だけでは順序が変わる）。
typeset -U path PATH
path=("$HOME/.bun/bin" "$HOME/.local/bin" "/etc/profiles/per-user/p4stela/bin" "/run/current-system/sw/bin" "/nix/var/nix/profiles/default/bin" $path)
export PATH
