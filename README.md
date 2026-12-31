# dotfiles

macOS は mise + Homebrew、Debian 13 (Linux / vm-box) は mise + apt、NixOS on Proxmox VM は Nix Flakes で管理する宣言的な環境構築。

mise の設定は `auto_env = true` の platform environments で macOS / Linux を自動的に分離する。共通設定は `mise/config.toml`、プラットフォーム固有の設定は `mise/config.<env>.toml` に置き、`~/.config/mise` へ個別ファイルを symlink して使う。

## 構成

```
.
├── .miserc.toml         # auto_env = true (~/.config/mise/miserc.toml へ symlink)
├── flake.nix            # NixOS (Proxmox) の flake
├── mise/
│   ├── config.toml          # 共通: [settings] [tools]
│   ├── config.macos.toml    # macOS: brew packages/taps, services, dotfiles
│   ├── config.linux.toml    # Linux 共通: node override, bash dotfiles
│   └── config.debian.toml   # Debian: apt packages
├── dotfiles/            # $HOME ミラー ([dotfiles] で配布)
│   ├── .bashrc              # Linux 用
│   ├── .zshrc               # macOS 用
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

## mise 設定の配置（macOS / Linux 共通）

`~/.config/mise` は実ディレクトリのまま、リポジトリの設定ファイルを個別に symlink する。**`~/.config/mise` 自体を symlink に置き換えない**こと。特に vm-box では Alma が `~/.config/mise/conf.d/alma.toml` を管理しているため、`conf.d/` を残したまま使う必要がある。

```bash
mkdir -p ~/.config/mise
ln -sfn ~/ghq/github.com/P4sTela/dotfiles/mise/config.toml ~/.config/mise/config.toml
ln -sfn ~/ghq/github.com/P4sTela/dotfiles/mise/config.macos.toml ~/.config/mise/config.macos.toml
ln -sfn ~/ghq/github.com/P4sTela/dotfiles/mise/config.linux.toml ~/.config/mise/config.linux.toml
ln -sfn ~/ghq/github.com/P4sTela/dotfiles/mise/config.debian.toml ~/.config/mise/config.debian.toml
ln -sfn ~/ghq/github.com/P4sTela/dotfiles/.miserc.toml ~/.config/mise/miserc.toml
```

- 従来手順で `~/.config/mise` 自体を `mise/` への symlink にしていた場合は、symlink だけを外して実ディレクトリを作り直す: `rm ~/.config/mise && mkdir -p ~/.config/mise`（macOS では `~/.config/mise` が symlink なら削除してから上記を実行）。
- `~/.config/mise/config.toml` に既存ファイルがある場合は symlink で上書きされるため、必要なら退避・マージする。
- `~/.config/mise/conf.d/alma.toml` など既存の `conf.d/` には触れない。
- `.miserc.toml` の `auto_env = true` により、macOS では `config.unix.toml` / `config.macos.toml` / `config.macos-arm64.toml`、Debian では `config.unix.toml` / `config.linux.toml` / `config.debian.toml` / `config.linux-x64.toml` が自動で読み込まれる（存在するファイルのみ）。
- mise 2026.12.16 以降は auto_env が Linux の distro family / WSL も認識する（vm-box の mise 2026.12.22 で `config.debian.toml` の自動適用を確認済み）。そのため Debian 固有の apt パッケージは `mise/config.debian.toml` に、Linux 共通の設定（node override や bash dotfiles）は `mise/config.linux.toml` に分けている。

## macOS (mise + Homebrew)

Mac には Nix を入れない。CLI ツール・runtime は `mise/config.toml`、macOS 固有の formula・tap・service・dotfiles は `mise/config.macos.toml` で管理する。

### 初回セットアップ

```bash
# Homebrew (公式インストーラ)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# mise
curl https://mise.run | sh

# dotfiles をクローン
ghq get github.com/P4sTela/dotfiles

# 上記「mise 設定の配置」の個別 symlink を実行

# ツールを入れてブートストラップ
mise install
mise bootstrap --dry-run
mise bootstrap
```

`mise/config.toml` が共通の `[settings]` / `[tools]` を、`mise/config.macos.toml` が `[bootstrap.packages]`（brew）/ `[bootstrap.brew.taps]` / `[bootstrap.services]` / `[dotfiles]` を宣言する。`dotfiles/` 配下の実ファイルが `[dotfiles]` により `~` へ symlink / copy される。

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

## Linux (Debian 13 / vm-box)

vm-box は Debian 13 (user agent) で、mise 管理の共通ツールに加えて最小限の apt パッケージと bash 用 dotfiles を使う。zsh はインストールしない前提。

### 初回セットアップ

```bash
# mise（未導入なら）
curl https://mise.run | sh

# dotfiles をクローン
ghq get github.com/P4sTela/dotfiles

# 上記「mise 設定の配置」の個別 symlink を実行
# ~/.config/mise は実ディレクトリのまま、conf.d/alma.toml を残す

mise install
mise bootstrap --dry-run
mise bootstrap
```

`mise/config.linux.toml` と `mise/config.debian.toml` が以下を宣言する:

- `mise/config.linux.toml` の `[tools]`: `node = "26"`（共通 `mise/config.toml` の `node = "24"` を Linux 向けに上書きし、vm-box の node 26 を維持）
- `mise/config.linux.toml` の `[dotfiles]`: `~/.bashrc`（`mode = "copy", create_if_missing = true`。既存の `~/.bashrc` がある場合は上書きしない。新規マシンのみ配置）
- `mise/config.debian.toml` の `[bootstrap.packages]`: `apt:git`, `apt:curl`, `apt:xdotool`

### vm-box での確認

```bash
mise config ls                  # config.toml / config.linux.toml / config.debian.toml / miserc.toml / conf.d/alma.toml が読み込まれる
mise bootstrap --dry-run         # apt パッケージと dotfiles の差分を確認（適用はしない）
mise dot status --missing
```

## よく使うコマンド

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

# Debian apt packages
mise bootstrap packages status --manager apt
mise bootstrap packages apply --manager apt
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

### Homebrew の扱い (macOS)

- formula は `mise/config.macos.toml` の `[bootstrap.packages]` に `"brew:<name>" = "latest"` で宣言する
- third-party tap は `[bootstrap.brew.taps]` に URL を宣言する（例: `dpx/dpx` for mousemory）
- 既存の cask（GUI アプリ）は当面 Homebrew 所有のまま維持し、`[bootstrap.packages]` には登録しない。`brew list --cask` / `brew upgrade --cask` で直接管理する
- mise は brew services 非対応。常駐サービスは `[bootstrap.services]` で管理する

### apt パッケージの扱い (Linux)

- パッケージは `mise/config.debian.toml` の `[bootstrap.packages]` に `"apt:<name>" = "latest"` で宣言する
- apt パッケージは最小限（vm-box で使う `git`, `curl`, `xdotool` など）に留める
- `mise dot apply` は `~/.bashrc` をコピーするため、既存環境では `create_if_missing = true` により上書きされない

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
