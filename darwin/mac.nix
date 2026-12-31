{
  ...
}:

{
  # Determinate Nix が /etc/nix/nix.conf と nix-daemon を管理するため、
  # nix-darwin 側の Nix 管理は無効化する（docs.determinate.systems/guides/nix-darwin）。
  nix.enable = false;

  system.stateVersion = 7;

  # launchd の user ドメインに出す agent の主ユーザー。
  system.primaryUser = "p4stela";

  users.users.p4stela = {
    name = "p4stela";
    home = "/Users/p4stela";
  };

  # /etc のシェル初期化は Determinate Nix と macOS 標準のものをそのまま使う。
  # nix-darwin に持たせると /etc/{bashrc,zshrc,zshenv,zprofile} を手で退避した上で、
  # 生成物 (brew shellenv / prompt suse / bindkey -e) が HM の ~/.zsh* と二重になる。
  programs.bash.enable = false;
  programs.zsh.enable = false;
  # Touch ID 用の /etc/pam.d/sudo_local も既存のまま残す（pam_tid.so が有効）。
  security.pam.services.sudo_local.enable = false;

  # Homebrew 本体・タップ・formula・cask を宣言的に管理する。
  # nix-homebrew は既存の /opt/homebrew を nix store 上の固定リビジョンへ移行する
  # （autoMigrate）。/opt/homebrew/Cellar の中身は引き継がれる。
  nix-homebrew = {
    enable = true;
    user = "p4stela";
    autoMigrate = true;
    # 第三者の tap を brew tap でそのまま使い続けられるようにする
    mutableTaps = true;
  };

  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      # まずは何も消さない。Brewfile 外のものを整理したくなったら "uninstall"。
      cleanup = "none";
    };

    taps = [
      "acsandmann/tap"
      "felixkratz/formulae"
      # mousemory (cask) はこの tap 由来
      "dpx/dpx"
    ];

    # brew に残すのは「GUI/TCC が絡むもの」「brew services で常駐するもの」
    # 「nixpkgs より brew が適切なもの」だけ。CLI は home/packages.nix 側。
    brews = [
      # nixpkgs の mole は同名の別プロジェクト（davrodpin/mole = SSH トンネル）。
      # 使っているのは tw93/mole（Mac の掃除/最適化）なので brew 側に置く。
      "mole"
      # dotfiles/.zshrc から source する zsh プラグイン（home-manager の
      # autosuggestion / syntaxHighlighting から移行）
      "zsh-autosuggestions"
      "zsh-syntax-highlighting"

      # brew services で常駐しているもの
      {
        name = "rift";
        start_service = true;
      }
      {
        name = "sketchybar";
        start_service = true;
      }
      {
        name = "borders";
        start_service = true;
      }
    ];

    casks = [
      "1password-cli"
      "font-sketchybar-app-font"
      "ghostty"
      "mousemory"
      "orbstack"
      "sf-symbols"
      "transmission"
      # wireshark という別名は同じ cask を指す重複なので wireshark-app に一本化
      "wireshark-app"
    ];
  };
}
