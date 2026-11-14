# AGENTS.md

This file provides guidance to coding agents (Claude Code, Codex, opencode, omp, …) when working with code in this repository.

## Repository Overview

Nix Flakes + nix-darwin + Home Manager + NixOS による宣言的な dotfiles リポジトリ。NixOS on Proxmox VM および macOS (Apple Silicon) 環境向け。

## Commands

### NixOS (Proxmox)

```bash
# 設定を適用
sudo nixos-rebuild switch --flake .#proxmox

# テスト（再起動なし）
sudo nixos-rebuild test --flake .#proxmox
```

### macOS (nix-darwin)

```bash
# 設定を適用 (home-manager も含めて切り替える)
sudo darwin-rebuild switch --flake .#mac

# nh 経由
nh darwin switch -H mac

# 初回適用 (nix-darwin をまだ持っていない場合)
nix run nix-darwin -- switch --flake .#mac

# ビルドだけ (sudo 不要)
nix run nix-darwin -- build --flake .#mac
```

### 共通

```bash
# 依存関係を更新
nix flake update

# 設定の検証
nix flake check
```

### devShell (プロジェクト開発環境)

詳細は README.md の「プロジェクト用 devShell の作り方」を参照。

```bash
# プロジェクトに flake.nix を作成後
echo 'use flake' > .envrc
direnv allow
```

## Architecture

### Flake 構成
- `flake.nix` - ルート flake。NixOS と nix-darwin の設定を定義
  - `nixosConfigurations.proxmox` - NixOS on Proxmox VM 用 (home-manager 未統合)
  - `darwinConfigurations.mac` - macOS (Apple Silicon) 用。nix-homebrew + home-manager を統合
- `nixos/common.nix` - 共通 NixOS 設定
- `nixos/proxmox/configuration.nix` - Proxmox VM 固有の NixOS 設定
- `nixos/proxmox/disk-config.nix` - disko によるディスク構成
- `darwin/mac.nix` - macOS システム設定 (`nix.enable = false`、`system.primaryUser`、homebrew の brews/casks/services)
- `home/mac.nix` - Home Manager の入口 (imports のみ)
- `home/{packages,shell,git,ssh,services,window-manager,nix}.nix` - 関心ごとに分割した HM モジュール
- `envs/<project>/flake.nix` - プロジェクト固有の開発環境 (参考用)

### 設定の追加方法
- macOS パッケージ追加: `home/packages.nix` の `home.packages` に追加
- NixOS システム設定: `nixos/common.nix` または `nixos/proxmox/configuration.nix` に追加
- プログラム設定: `home/*.nix` のうち該当するモジュールに `programs.<name>` を追加
- Homebrew パッケージ/cask: `darwin/mac.nix` の `homebrew.brews` / `homebrew.casks` に追加 (brew コマンド直叩きはしない)
- brew → nix へ移すときは `nix eval --impure --expr 'let p = import <nixpkgs> {}; in p.<name>.meta'` で description/homepage を必ず照合する（nixpkgs の `mole` は SSH トンネルで、brew の `mole` とは別プロジェクト、のように同名別物がある）

### シークレット
`~/.secrets` から読み込み (git 管理外)

## TODO

- [ ] `~/.config/ghostty/config` を dotfiles に統合
- [ ] `~/.config/zellij/` (config.kdl, layouts) を dotfiles に統合
- [ ] `~/.config/yazi/yazi.toml` を dotfiles に統合
- [ ] Secrets 管理を 1Password CLI + SOPS で実装 (詳細: `docs/plans/secrets-management.md`)
