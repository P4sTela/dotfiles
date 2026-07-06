# Proxmox VM への Tailscale 追加

## 背景

現在 Proxmox 上の NixOS VM (`nixos/proxmox/configuration.nix`) には Tailscale が入っておらず、
別の tailnet ノード `sato-dev.tailac4d0.ts.net` に `ssh -l root -o PreferredAuthentications=password`
でログインしてから踏み台にしてアクセスしている。この踏み台を経由せず、proxmox VM 自体を
tailnet に参加させて直接アクセスできるようにしたい。

## 目的

- proxmox VM を tailnet の一員にし、tailnet 経由で直接 SSH できるようにする。
- subnet router / exit node 化はしない（このホスト自身へのアクセスのみが目的）。

## 変更内容

`nixos/proxmox/configuration.nix` に以下を追加する。

```nix
services.tailscale.enable = true;
```

- これにより `tailscaled` が有効化され、systemd サービスとして起動する。
- authkey などの認証情報は Nix の宣言的設定には含めない。デプロイ後に一度だけ手動で
  `sudo tailscale up` を実行し、表示される認証 URL でブラウザ認証を行う運用とする
  （secrets 管理の仕組み自体がこのリポジトリにまだ無いため、現状はこれが最も単純）。
- SSH アクセスは既存の `services.openssh`（`PermitRootLogin = "prohibit-password"`、
  root 用公開鍵は設定済み）をそのまま使う。`tailscale ssh` は使わない。
- `services.openssh.openFirewall` はデフォルトで `true` のため、tailscale0 インターフェース
  経由でも追加のファイアウォール設定なしで TCP 22 は通る。
- Tailscale の UDP ホールパンチ用ポート（41641）はファイアウォールで開けない。DERP リレー
  経由で動作させ、直接接続率に問題が出た場合に後から `networking.firewall.allowedUDPPorts`
  へ追加を検討する。

## 運用フロー

1. `nixos-anywhere` でデプロイ
2. 初回のみ `sudo tailscale up` を実行してブラウザ認証
3. 以降は tailnet の IP または MagicDNS 名で `ssh root@<proxmox>` のように直接アクセス
   （sato-dev を踏み台にする必要がなくなる）

## スコープ外

- サブネットルーター化・exit node 化
- sops-nix / agenix 等による authkey の宣言的管理（将来 secrets 管理基盤を入れた際に再検討）
- root のパスワード認証追加（既存の公開鍵認証で十分と判断）
