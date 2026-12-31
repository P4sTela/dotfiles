# AGENTS.md

This file provides guidance to coding agents (Claude Code, Codex, opencode, omp, …) when working with code in this repository.

## Repository Overview

macOS（Apple Silicon）の環境は **mise + Homebrew**、Debian 13 (Linux / vm-box) は **mise + apt** で管理し、dotfiles は mise の `[dotfiles]` で配布する。mise の platform environments (`auto_env = true`) で macOS / Linux を分離する。Nix Flakes は NixOS on Proxmox VM 用のみ（Mac に Nix は入れない）。

## Commands

### macOS (mise)

```bash
# 状態確認
mise bootstrap status
mise bootstrap status --missing
mise dot status --missing

# 設定の適用
mise install
mise bootstrap --dry-run
mise bootstrap
# リポジトリ追従のブートストラップを使っている場合
mise bootstrap --update

# dotfiles
mise dot diff ~/.zshrc
mise dot apply

# Homebrew formula / user service
mise bootstrap packages status
mise bootstrap packages apply
mise bootstrap services status
mise bootstrap services apply

# 切り戻し
mise dot unapply ~/.zshrc
mise uninstall <tool>@<version>
mise bootstrap services remove <service>
```

### NixOS (Proxmox)

Mac には Nix が無いため、VM 上でビルド・適用する。

```bash
# VM 上で
nixos-rebuild switch --flake github:P4sTela/dotfiles#proxmox

# テスト（再起動なし）
nixos-rebuild test --flake github:P4sTela/dotfiles#proxmox
```

## Architecture

- `flake.nix` - NixOS on Proxmox VM 用の flake (`nixosConfigurations.proxmox` のみ)
- `.miserc.toml` - `~/.config/mise/miserc.toml` へ個別 symlink する mise 起動設定（`auto_env = true`）
- `mise/config.toml` - 全プラットフォーム共通の宣言的設定
  - `[settings]` - `experimental = true`、`dotfiles.root = "~/ghq/github.com/P4sTela/dotfiles/dotfiles"`
  - `[tools]` - mise registry の CLI / runtime
- `mise/config.macos.toml` - macOS 専用設定（auto_env で自動適用）
  - `[bootstrap.packages]` - Homebrew formula（`"brew:<name>" = "latest"`）
  - `[bootstrap.brew.taps]` - third-party tap
  - `[bootstrap.services]` - 常駐サービス（pueued）
  - `[dotfiles]` - `dotfiles/` から `~` への配布ルール（zsh など）
- `mise/config.linux.toml` - Linux 共通設定（auto_env で自動適用）
  - `[tools]` - `node = "26"`（共通の node 24 を Linux / vm-box 向けに上書き）
  - `[dotfiles]` - bash 用 dotfile（`~/.bashrc`、`create_if_missing = true`）
- `mise/config.debian.toml` - Debian 系 Linux 専用設定（auto_env で自動適用、mise 2026.12.16+ の distro family 認識）
  - `[bootstrap.packages]` - Debian apt パッケージ（`git`, `curl`, `xdotool` など最小限）
- `dotfiles/` - `$HOME` ミラー（Linux: `.bashrc` / macOS: `.zshrc`, `.zshenv`, `.zprofile`, `.config/starship.toml`, `.config/git/config`, `.ssh/config`, `Library/Application Support/pueue/pueue.yml`）
- `~/.config/mise` は実ディレクトリのまま、`mise/config*.toml`（`config.toml`, `config.macos.toml`, `config.linux.toml`, `config.debian.toml`）と `.miserc.toml` を個別 symlink する（vm-box の `conf.d/alma.toml` を残すため、ディレクトリ全体を symlink しない）
- `nixos/common.nix` - 共通 NixOS 設定
- `nixos/proxmox/configuration.nix` - Proxmox VM 固有の NixOS 設定
- `nixos/proxmox/disk-config.nix` - disko によるディスク構成
- `envs/<project>/flake.nix` - プロジェクト固有の開発環境（参考用）

## 設定の追加方法

- CLI / runtime: `mise/config.toml` の `[tools]` に追加（`gh` は registry 名 `github-cli`。未登録なら `brew:` へ）
- macOS: Homebrew formula は `mise/config.macos.toml` の `[bootstrap.packages]` に `"brew:<name>" = "latest"`、macOS 用 dotfile は `mise/config.macos.toml` の `[dotfiles]` に追加
- Linux 共通: Linux 用 dotfile は `mise/config.linux.toml` の `[dotfiles]` に追加、Linux 共通の tool override は `mise/config.linux.toml` の `[tools]` に追加
- Debian: apt パッケージは `mise/config.debian.toml` の `[bootstrap.packages]` に `"apt:<name>" = "latest"`（最小限）
- dotfile: `dotfiles/<相対パス>` に実ファイルを置き、各プラットフォーム設定の `[dotfiles]` に `"~/<相対パス>" = { mode = "symlink" }`（または `copy`）を追加。一箇所に書く
- 常駐サービス: `[bootstrap.services.<name>]`（macOS は `~/Library/LaunchAgents/dev.mise.<name>.plist`）
- NixOS システム設定: `nixos/common.nix` または `nixos/proxmox/configuration.nix` に追加
- 既存の cask（GUI アプリ）は Homebrew 所有のまま。`[bootstrap.packages]` には登録しない
- Mac に Nix を入れる変更をしない（Nix は proxmox 側のみ）

## シークレット

`~/.secrets` から読み込み (git 管理外)

## TODO

- [ ] `~/.config/ghostty/config` を dotfiles に統合
- [ ] `~/.config/zellij/` (config.kdl, layouts) を dotfiles に統合
- [ ] `~/.config/yazi/yazi.toml` を dotfiles に統合
- [ ] Secrets 管理を 1Password CLI + SOPS で実装
