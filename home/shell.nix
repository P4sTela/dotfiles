{
  config,
  lib,
  ...
}:

let
  # PATH の前置き。.zshenv / .zprofile の両方から同じ配列を組み立てる。
  # 順序 = bun → ~/.local/bin → home profile → system profile → nix default。
  # home.profileDirectory は nix-darwin では /etc/profiles/per-user/<user>、
  # standalone では ~/.nix-profile になる。
  pathPrefix = lib.concatStringsSep " " [
    "\"$HOME/.bun/bin\""
    "\"$HOME/.local/bin\""
    "\"${config.home.profileDirectory}/bin\""
    "\"/run/current-system/sw/bin\""
    "\"/nix/var/nix/profiles/default/bin\""
  ];
in

{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    enableCompletion = true;

    # Homebrew がインストールする zsh 補完 (例: fastfetch) を compinit 前に fpath へ追加
    completionInit = ''
      fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
      autoload -U compinit && compinit
    '';

    shellAliases = {
      ls = "eza";
      la = "eza -la";
      cat = "bat";
    };

    # cargo/rustup が実際に使われているため、環境変数として引き継ぐ
    envExtra = ''
      . "$HOME/.cargo/env"

      # PATH の前置きは login/non-login で同じ順序になるよう .zshenv と
      # .zprofile の両方で適用する（/etc/zprofile の path_helper が
      # システムの PATH を組み直すため、片方だけでは順序が変わる）。
      typeset -U path PATH
      path=(${pathPrefix} $path)
      export PATH
    '';

    # home-manager は zsh 有効時に .zprofile も生成するため、
    # Homebrew インストーラーが入れていた shellenv をここに移植する。
    # brew shellenv は PATH を前置きするので、PATH の組み直しはその後で行う。
    profileExtra = ''
      eval "$(/opt/homebrew/bin/brew shellenv)"

      typeset -U path PATH
      path=(${pathPrefix} $path)
      export PATH
    '';

    initContent = ''
      # 対話シェルで # コメントを有効化
      setopt interactive_comments

      # Load secrets from local file (not tracked in git)
      if [ -f ~/.secrets ]; then
        source ~/.secrets
      fi

      # OrbStack
      source ~/.orbstack/shell/init.zsh 2>/dev/null || :
    '';
  };
}
