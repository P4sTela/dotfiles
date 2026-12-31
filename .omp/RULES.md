# RULES

- 設定の置き場: macOS は `mise/config.toml` の `[tools]` / `[bootstrap.packages]` / `[bootstrap.brew.taps]` / `[bootstrap.services]` / `[dotfiles]` と `dotfiles/`。NixOS は `nixos/`。
- CLI ツールは `mise/config.toml` の `[tools]`、Homebrew formula は `[bootstrap.packages]` の `"brew:<name>"`。dotfile は `dotfiles/` に実ファイルを置き `[dotfiles]` に追加する。既存の cask は Homebrew 所有のまま。
- Mac に Nix を入れる変更をしない。Nix は Proxmox VM (NixOS) 専用。
- 変更後は `mise dot status --missing` と、必要に応じて `mise install` で確認する。`mise bootstrap` / `mise bootstrap services apply` / `mise bootstrap packages apply` などのシステム適用はユーザーが実行する。
- ファイル編集は `edit` ツールを使う。`sed -i` / `perl -i` で書き換えない。
