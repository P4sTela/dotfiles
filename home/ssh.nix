{
  ...
}:

{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "~/.orbstack/ssh/config" ];
    settings = {
      "github.com" = {
        HostName = "github.com";
        User = "git";
      };
      "*" = {
        IdentityAgent = "\"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock\"";
        ForwardAgent = true;
      };
      "sato-dev" = {
        # NetBird の MagicDNS 名（100.0.0.242 に解決される）
        HostName = "sato-dev.netbird.selfhosted";
        User = "root";
        PreferredAuthentications = "password";
        ControlMaster = "auto";
        ControlPath = "/tmp/ssh-cm-%r@%h-%p";
        ControlPersist = "4h";
      };
      # DESKTOP-FJTPN2S の WSL2 NixOS。ログインシェルが fish なので
      # `ssh win bash -lc '...'` / `ssh win bash -s < script` で叩くこと。
      "win" = {
        HostName = "192.168.1.3";
        User = "p4stela";
        ControlMaster = "auto";
        ControlPath = "/tmp/ssh-cm-%r@%h-%p";
        ControlPersist = "4h";
      };
      # ネイティブ Windows OpenSSH Server（:22 は WSL への portproxy が占有）。
      "win-native" = {
        HostName = "192.168.1.3";
        Port = 2222;
        User = "p4stela";
      };
    };
  };
}
