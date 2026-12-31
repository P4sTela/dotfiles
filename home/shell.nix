{ ... }:

{
  # 設定ファイルと shell integration は mise の [dotfiles] で管理する。
  # ここでは移行期間中、パッケージの供給だけを home-manager に残す。
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = false;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = false;
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = false;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = false;
  };
}
