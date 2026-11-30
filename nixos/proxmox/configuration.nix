# NixOS on Proxmox VM 設定 (UEFI / VirtIO)
{ config, pkgs, lib, modulesPath, ... }:

{
  imports = [
    # VirtIO (virtio_blk / virtio_net 等) の initrd モジュールを有効化
    (modulesPath + "/profiles/qemu-guest.nix")
    ../common.nix
    ./disk-config.nix
  ];

  nixpkgs.config.allowUnfree = true;

  networking.hostName = "proxmox";

  # DHCP でネットワーク取得
  networking.useDHCP = lib.mkDefault true;

  # root での SSH ログインを許可 (公開鍵のみ / ラボ用途)
  # common.nix の PermitRootLogin = "no" をこのホストだけ上書き
  services.openssh.settings.PermitRootLogin = lib.mkForce "prohibit-password";
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAwN9ZPsnvpCcR72ofZwj9sc8OU1MrNwuc+YkQ5VYumY"
  ];

  # Proxmox / QEMU ゲストエージェント
  services.qemuGuest.enable = true;

  # NetBird (デスクトップ環境がないため UI なしでインストール)
  services.netbird.enable = true;

  # ブートローダー (UEFI / systemd-boot)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # ESP を /boot/efi にマウントしているため明示
  boot.loader.efi.efiSysMountPoint = "/boot/efi";

  # このホスト固有のパッケージ
  environment.systemPackages = with pkgs; [
    # コンテナベースのネットワークラボ (Docker は common.nix で有効化済み)
    containerlab

    # 診断・解析
    tcpdump
    wireshark-cli # tshark
    mtr
    traceroute
    nmap
    socat
    netcat-gnu
    dnsutils # dig / nslookup
    ethtool

    # トラフィック生成・帯域測定
    iperf3
    netperf
    netsniff-ng # trafgen など
    (python3.withPackages (ps: with ps; [ scapy ]))

    # Ghostty の xterm-ghostty terminfo（SSH ガーバル入力対策）
    # nixpkgs の ghostty パッケージの terminfo 出力を明示的にインストール
    ghostty.terminfo
  ];

  # ~/.local/bin を PATH に入れる（omp を /root/.local/bin に置いている）
  environment.localBinInPath = true;

  # Orca の headless サーバー（worker の実行先。ボットは lenovo-nb）
  # 配布物は GitHub Release の orca-server-linux-x64 を /opt/orca-server/<ver> に置き、
  # /opt/orca-server/current をリンクで差し替えて更新する（nix 管理外、nix-ld で動く）
  systemd.services.orca-serve = {
    description = "Orca runtime server (headless)";
    after = [ "network-online.target" "netbird.service" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    # worker が使う omp・gh・git をここから探す
    path = [ "/root/.local" "/root/.nix-profile" "/run/current-system/sw" ];
    environment.HOME = "/root";
    serviceConfig = {
      ExecStart = "/opt/orca-server/current/bin/orca-ide serve --bind 100.0.0.75 --pairing-address 100.0.0.75 --port 6768";
      Restart = "on-failure";
      RestartSec = 10;
      # 実験（relay・sim）と CPU を分ける
      CPUAffinity = "0-3";
      MemoryMax = "4G";
    };
  };

  # NixOS の状態バージョン
  system.stateVersion = "25.05";
}
