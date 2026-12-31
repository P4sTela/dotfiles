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

}
