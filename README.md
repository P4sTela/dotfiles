# dotfiles

macOS は mise + Homebrew、NixOS on Proxmox VM は Nix Flakes で管理する宣言的な環境構築。

## macOS (mise + Homebrew)

Mac には Nix を入れない。CLI ツール・runtime は mise、GUI アプリ / 一部の formula は Homebrew、dotfiles は mise の `[dotfiles]` で配布する。

### 初回セットアップ

```bash
# Homebrew (公式インストーラ)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# mise
curl https://mise.run | sh

# dotfiles をクローン
ghq get github.com/P4sTela/dotfiles

# mise のグローバル設定をリポジトリの mise/ へ symlink
mkdir -p ~/.config
ln -s ~/ghq/github.com/P4sTela/dotfiles/mise ~/.config/mise

# ツールを入れてブートストラップ
mise install
mise bootstrap --dry-run
mise bootstrap
```

`mise/config.toml` が `[settings]` / `[tools]` / `[bootstrap.packages]` / `[bootstrap.brew.taps]` / `[bootstrap.services]` / `[dotfiles]` を宣言する。`dotfiles/` 配下の実ファイルが `[dotfiles]` により `~` へ symlink / copy される。

### 更新

```bash
cd ~/ghq/github.com/P4sTela/dotfiles
git pull
mise install
mise bootstrap --dry-run
mise bootstrap

# --from / --update でブートストラップ元を追従している場合
mise bootstrap --update
```

### GUI アプリの PATH (mise shims + Homebrew)

Spotlight/Dock から起動した GUI アプリはシェルの `mise activate` を継承しないため、ユーザードメイン全体の PATH を設定する。**root 権限が必要で、適用後に再起動が必要。**

```bash
sudo launchctl config user path "$HOME/.local/share/mise/shims:$HOME/.local/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
# Configuration applied. You must reboot for changes to take effect.
```

`Configuration applied. You must reboot for changes to take effect.` と表示されたら macOS を再起動する。

設定後の確認 (GUI アプリの子プロセスの PATH):

```bash
/bin/ps -wwwEp $(pgrep -x supacode | head -1) | tr ' ' '\n' | grep '^PATH='
```

### よく使うコマンド

```bash
# 全体の状態
mise bootstrap status
mise bootstrap status --missing

# ツール
mise ls --current
mise install
mise up

# dotfiles
mise dot status --missing
mise dot diff ~/.zshrc
mise dot apply

# Homebrew packages / services
mise bootstrap packages status
mise bootstrap packages apply
mise bootstrap services status
mise bootstrap services apply
```

### 切り戻し

```bash
# dotfiles を 1 ファイル戻す（git の管理下に戻して再適用）
git -C ~/ghq/github.com/P4sTela/dotfiles checkout -- dotfiles/.zshrc
mise dot apply

# mise が配置したファイルを外す
mise dot unapply ~/.zshrc

# 上書き前の退避を確認
ls ~/.local/state/mise/dotfiles-backups/

# ツールを戻す
mise ls --current
mise uninstall <tool>@<version>

# サービスを止めて外す（例: pueued）
mise bootstrap services remove pueued

# 最後に適用した記録
mise bootstrap status --last-applied

# コミット単位で設定を戻す
git -C ~/ghq/github.com/P4sTela/dotfiles revert <commit>
mise bootstrap --dry-run
mise bootstrap
```

`mise bootstrap packages prune --dry-run --manager brew` で宣言外の brew formula を確認できる（削除は `--dry-run` を外す）。

### Homebrew の扱い

- formula は `mise/config.toml` の `[bootstrap.packages]` に `"brew:<name>" = "latest"` で宣言する
- third-party tap は `[bootstrap.brew.taps]` に URL を宣言する（例: `dpx/dpx` for mousemory）
- 既存の cask（GUI アプリ）は当面 Homebrew 所有のまま維持し、`[bootstrap.packages]` には登録しない。`brew list --cask` / `brew upgrade --cask` で直接管理する
- mise は brew services 非対応。常駐サービスは `[bootstrap.services]` で管理する

## NixOS on Proxmox

Mac には Nix が無いため、VM 上でビルド・適用する。`flake.nix` の `nixosConfigurations.proxmox` が設定。

```bash
# VM に ssh して適用
ssh root@<tailscale上のホスト名>
nixos-rebuild switch --flake github:P4sTela/dotfiles#proxmox

# テスト（再起動なし）
nixos-rebuild test --flake github:P4sTela/dotfiles#proxmox
```

VM に dotfiles を clone している場合は `cd ~/ghq/github.com/P4sTela/dotfiles && nixos-rebuild switch --flake .#proxmox`。

初回デプロイは Nix が使える別ホスト（Linux など）から `nixos-anywhere` で行う:

```bash
nix run github:nix-community/nixos-anywhere -- --flake .#proxmox root@<installer起動時のIP>
```

デプロイ完了後、VM 上で一度だけ `sudo tailscale up` を実行し、ブラウザ認証で tailnet に参加させる。

## プロジェクト用 devShell

Mac には Nix が無いため、プロジェクトの flake devShell は mise の experimental flake 機能で使う。

```toml
# プロジェクトの mise.toml
[settings]
experimental = true

[flake]
shell = "default"
```

```bash
mise trust
mise install
mise exec --flake -- cargo --version
```

既存の flake 例は `envs/mogok/flake.nix` を参照。direnv のフックは入っているが、`use flake` には Nix が必要なので Mac では上記の mise flake を使う。

## 構成

```
.
├── flake.nix            # NixOS (Proxmox) の flake
├── mise/
│   └── config.toml      # [settings] [tools] [bootstrap.*] [dotfiles]
├── dotfiles/            # $HOME ミラー ([dotfiles] で配布)
│   ├── .zshrc
│   ├── .zshenv
│   ├── .zprofile
│   ├── .config/
│   │   ├── starship.toml
│   │   └── git/config
│   ├── .ssh/config
│   └── Library/Application Support/pueue/pueue.yml
├── nixos/
│   ├── common.nix       # 共通 NixOS 設定
│   └── proxmox/
│       ├── configuration.nix  # Proxmox VM 固有設定
│       └── disk-config.nix    # disko ディスク構成
└── envs/
    └── mogok/           # プロジェクト固有の開発環境例
        └── flake.nix
```
