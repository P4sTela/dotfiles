{
  imports = [
    ./packages.nix
    ./shell.nix
    ./git.nix
    ./ssh.nix
    ./services.nix
    ./window-manager.nix
    ./nix.nix
  ];

  home.stateVersion = "25.11";

  home.username = "p4stela";
  home.homeDirectory = "/Users/p4stela";

  # 再ビルドで UI から消えた世代を戻すときのため CLI を残す
  programs.home-manager.enable = true;
}
