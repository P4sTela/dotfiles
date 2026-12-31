{ pkgs, ... }:

{
  # Phase 5 で nix を撤去するまで残す nix 専用ツール。
  # CLI ツール・runtime は mise/config.toml の [tools] / [bootstrap.packages] へ移行済み。
  home.packages = with pkgs; [
    nil
    nixd
    nixfmt
  ];
}
