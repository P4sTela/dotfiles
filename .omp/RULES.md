# RULES

- 設定の置き場: NixOS は `nixos/`、macOS のシステム層は `darwin/mac.nix`、Home Manager は `home/*.nix`。追加したら該当ファイルに置く。
- CLI ツールは `home/packages.nix`（nix）。GUI アプリと brew services は `darwin/mac.nix` の `homebrew.brews` / `homebrew.casks`。`brew install` を直接叩かない。
- 変更後は `nix run nix-darwin -- build --flake .#mac` を通す。`switch`（要 sudo）はユーザーが実行する。
- ファイル編集は `edit` ツールを使う。`sed -i` / `perl -i` で書き換えない。
