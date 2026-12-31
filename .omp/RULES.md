# RULES

- 設定の置き場: 共通は `mise/config.toml` の `[settings]` / `[tools]`、macOS は `mise/config.macos.toml` の `[bootstrap.packages]` / `[bootstrap.brew.taps]` / `[bootstrap.services]` / `[dotfiles]`、Linux 共通は `mise/config.linux.toml` の `[tools]` / `[dotfiles]`、Debian は `mise/config.debian.toml` の `[bootstrap.packages]`、dotfiles 実ファイルは `dotfiles/`。NixOS は `nixos/`。platform environments は `.miserc.toml` の `auto_env = true` で有効化する。
- CLI ツールは `mise/config.toml` の `[tools]`（Linux 向け override は `mise/config.linux.toml`）、Homebrew formula は `mise/config.macos.toml` の `[bootstrap.packages]` の `"brew:<name>"`、apt パッケージは `mise/config.debian.toml` の `[bootstrap.packages]` の `"apt:<name>"`（vm-box で使う最小限）。dotfile は `dotfiles/` に実ファイルを置き、該当プラットフォームの `[dotfiles]` に追加する。既存の cask は Homebrew 所有のまま。
- `~/.config/mise` は実ディレクトリのまま個別ファイル (`config.toml`, `config.macos.toml`, `config.linux.toml`, `config.debian.toml`, `miserc.toml`) を symlink する。ディレクトリ全体を symlink しない（vm-box の `conf.d/alma.toml` を残すため）。
- Mac に Nix を入れる変更をしない。Nix は Proxmox VM (NixOS) 専用。
- 変更後は `mise config ls` / `mise bootstrap --dry-run` / `mise dot status --missing` と、必要に応じて `mise install` で確認する。`mise bootstrap` / `mise bootstrap services apply` / `mise bootstrap packages apply` などのシステム適用はユーザーが実行する。
- ファイル編集は `edit` ツールを使う。`sed -i` / `perl -i` で書き換えない。
