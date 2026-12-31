{ ... }:

{
  # 最後の darwin-rebuild switch で旧 home-manager の symlink / launchd agent を
  # 片付けるための最小構成。このコミット後に home/ ごと削除する。
  home.stateVersion = "25.11";

  home.username = "p4stela";
  home.homeDirectory = "/Users/p4stela";
}
