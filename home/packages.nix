{ pkgs, ... }:

{
  home.packages = with pkgs; [
    gh
    ghq
    lazygit
    fzf
    ripgrep
    eza
    bat
    btop
    nodejs_24
    neovim
    uv
    bun
    ni
    aria2
    fd
    tree
    wget
    nil
    nixd
    nixfmt

    # Mac-specific packages
    ffmpeg
  ];
}
