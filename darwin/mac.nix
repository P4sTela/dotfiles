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
    ];

    # brew に残すのは「GUI/TCC が絡むもの」「brew services で常駐するもの」
    # 「nixpkgs より brew が適切なもの」だけ。CLI は home/packages.nix 側。
    brews = [
      # nixpkgs 版が 1.5.5pre のため、安定版の brew を残す
      "duti"
      # nixpkgs から削除済み（insecure）
      "telnet"
      # imozuru などが /opt/homebrew/bin/python3 を明示して使う
      "python@3.15"
      # ~/.gnupg と gpg CLI を使うため（poppler の依存として入っていた）
      "gnupg"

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
      "wireshark"
      "wireshark-app"
    ];
  };
}
