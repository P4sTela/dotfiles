# dotfiles

Nix Flakes + Home Manager + NixOS による宣言的な環境構築

## セットアップ

### NixOS on Proxmox (初回デプロイ)

Proxmox VM は home-manager を統合しておらず、リモートの VM に対して
`nixos-anywhere` で直接インストールする運用。作業機 (Mac など) 側でクローンし、
NixOS installer で起動した VM の IP に向けて実行する。

```bash
# dotfiles をクローン (作業機側)
ghq get github.com/P4sTela/dotfiles
cd ~/ghq/github.com/P4sTela/dotfiles

# disko によるパーティショニング + NixOS インストールをリモートに実行
nix run github:nix-community/nixos-anywhere -- --flake .#proxmox root@<installer起動時のIP>
```

デプロイ完了後、VM 上 (または SSH 越し) で一度だけ `sudo tailscale up` を実行し、
ブラウザ認証で tailnet に参加させる。以降は tailnet 経由で直接 SSH できる。

### macOS

```bash
# Nix のインストール (まだの場合)
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install

# dotfiles をクローン
ghq get github.com/P4sTela/dotfiles
cd ~/ghq/github.com/P4sTela/dotfiles

# Home Manager 設定を適用
nix run home-manager -- switch --flake .#mac
```

#### GUI アプリから Nix の bin を使えるようにする (任意)

Spotlight/Dock から起動した GUI アプリ (例: supacode) は `launchctl setenv`
(home-manager の launchd エージェント) では PATH を継承しないため、ユーザー
ドメイン全体の PATH を設定する。**root 権限が必要で、適用後に再起動が必要。**

```bash
sudo launchctl config user path "$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
# 設定後に macOS を再起動する
```

設定後の確認 (GUI アプリの子プロセスの PATH):

```bash
/bin/ps -wwwEp $(pgrep -x supacode | head -1) | tr ' ' '\n' | grep '^PATH='
```

## コマンド

### NixOS (Proxmox, 2 回目以降の更新)

作業機 (Mac, aarch64-darwin) では x86_64-linux をクロスビルドできないため、
`--build-host` で対象 VM 自身にビルドさせる (`--target-host` と同じホスト)。

```bash
# 設定を適用
nixos-rebuild switch --flake .#proxmox --target-host root@<tailscale上のホスト名> --build-host root@<tailscale上のホスト名>

# テスト（再起動なし）
nixos-rebuild test --flake .#proxmox --target-host root@<tailscale上のホスト名> --build-host root@<tailscale上のホスト名>
```

### macOS

```bash
# 設定を適用
home-manager switch --flake .#mac
```

### 共通

```bash
# 依存関係を更新
nix flake update

# 設定の検証
nix flake check
```

## 構成

```
.
├── flake.nix           # ルート flake (NixOS + Home Manager)
├── home/
│   └── mac.nix         # macOS 用 Home Manager 設定
├── nixos/
│   ├── common.nix      # 共通 NixOS 設定
│   └── proxmox/
│       ├── configuration.nix  # Proxmox VM 固有設定
│       └── disk-config.nix    # disko ディスク構成
└── envs/
    └── mogok/          # プロジェクト固有の開発環境例
        └── flake.nix
```

## プロジェクト用 devShell の作り方

### 1. プロジェクトに flake.nix を作成

```nix
{
  description = "Project dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      # 複数システム対応
      forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ];
    in
    {
      devShells = forAllSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShell {
            buildInputs = with pkgs; [
              nodejs_22
              pnpm
              # 必要なパッケージを追加
            ];
          };
        });
    };
}
```

### 2. direnv で自動有効化

```bash
echo 'use flake' > .envrc
direnv allow
```

これで、ディレクトリに入ると自動的に開発環境が有効になります。

### よく使うパッケージ例

```nix
# Node.js
nodejs_22 pnpm bun

# Python
python313 uv

# Rust (バージョン固定する場合は rust-overlay を使用)
cargo rustc

# Go
go

# その他
jq yq-go awscli2
```
