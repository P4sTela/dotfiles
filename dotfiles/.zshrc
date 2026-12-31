# mise
eval "$(mise activate zsh)"

typeset -U path cdpath fpath manpath

# Homebrew がインストールする zsh 補完 (例: fastfetch) を compinit 前に fpath へ追加
fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
autoload -U compinit && compinit

# zsh-autosuggestions
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_STRATEGY=(history)

# zoxide
eval "$(zoxide init zsh)"

# History options should be set in .zshrc and after oh-my-zsh sourcing.
# See https://github.com/nix-community/home-manager/issues/177.
HISTSIZE="10000"
SAVEHIST="10000"

HISTFILE="$HOME/.zsh_history"
[[ -d ${HISTFILE:h} ]] || mkdir -p "${HISTFILE:h}"

# fzf
if [[ $options[zle] = on ]]; then
  eval "$(fzf --zsh)"
fi

# Set shell options
setopt HIST_FCNTL_LOCK HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY \
  NO_APPEND_HISTORY NO_EXTENDED_HISTORY NO_HIST_EXPIRE_DUPS_FIRST \
  NO_HIST_FIND_NO_DUPS NO_HIST_IGNORE_ALL_DUPS NO_HIST_SAVE_NO_DUPS

# 対話シェルで # コメントを有効化
setopt interactive_comments

# Load secrets from local file (not tracked in git)
if [ -f ~/.secrets ]; then
  source ~/.secrets
fi

# OrbStack
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# starship
if [[ $TERM != "dumb" ]]; then
  eval "$(starship init zsh)"
fi

# direnv
eval "$(direnv hook zsh)"

alias -- cat=bat
alias -- la='eza -la'
alias -- ls=eza

# zsh-syntax-highlighting (末尾に置く)
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main)
