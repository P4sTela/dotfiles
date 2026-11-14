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
    python3

    # brew から移した CLI（GUI の cask と brew services だけ brew 側に残す）
    cmake
    exiftool
    fastfetch
    mkcert
    mole
    ninja
    pkgconf
    poppler
    rclone
    restic
    tesseract # 全言語の tessdata 入り（brew 版は eng のみ）
    yt-dlp
  ];
}
