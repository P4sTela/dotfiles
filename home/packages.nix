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
    fd
    tree
    nil
    nixd
    nixfmt

    # Mac-specific packages
    ffmpeg
    python3

    # brew から移した CLI（GUI の cask と brew services だけ brew 側に残す）
    exiftool
    fastfetch
    mkcert
    mole
    poppler
    restic
    tesseract # 全言語の tessdata 入り（brew 版は eng のみ）
    yt-dlp
  ];
}
