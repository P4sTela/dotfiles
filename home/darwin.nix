{ pkgs, config, ... }:

{
  imports = [ ./common.nix ];

  home.username = "p4stela";
  home.homeDirectory = "/Users/p4stela";

  home.packages = with pkgs; [
    # Mac-specific packages
    ffmpeg
  ];

  # macOS-specific fish configuration
  programs.fish.interactiveShellInit = ''
    # Homebrew
    eval (/opt/homebrew/bin/brew shellenv)
    if test -d /opt/homebrew/share/fish/vendor_completions.d
      contains /opt/homebrew/share/fish/vendor_completions.d $fish_complete_path
      or set -p fish_complete_path /opt/homebrew/share/fish/vendor_completions.d
    end

    # OrbStack
    source ~/.orbstack/shell/init2.fish 2>/dev/null || :

    # LM Studio CLI
    set -gx PATH $PATH /Users/p4stela/.lmstudio/bin
  '';

  # pueue: CLI プロセススケジューラ/マネージャ。
  # home-manager の services.pueue は macOS では launchd.agents.pueued を生成し、
  # pueue パッケージのインストールと pueued デーモンの自動起動を行う。
  services.pueue.enable = true;

  # ログイン時に launchctl ドメインの PATH に Nix の bin を設定するエージェント。
  # 注: Spotlight/Dock 経由で起動する GUI アプリはこれを継承しない。
  # GUI アプリに PATH を通すには `sudo launchctl config user path ...` が必要 (README 参照)。
  launchd.agents.setNixPath = {
    enable = true;
    config = {
      ProgramArguments = [
        "/bin/sh"
        "-c"
        ''
          /bin/launchctl setenv PATH "${config.home.homeDirectory}/.nix-profile/bin:/nix/var/nix/profiles/default/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
        ''
      ];
      RunAtLoad = true;
    };
  };

  # 1Password SSH signing (macOS)
  programs.git.settings."gpg \"ssh\"".program =
    "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";

  # macOS-specific SSH configuration
  programs.ssh = {
    includes = [ "~/.orbstack/ssh/config" ];
    settings = {
      "*" = {
        ForwardAgent = true;
        IdentityAgent = "\"~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock\"";
      };
      "wsl" = {
        HostName = "100.75.46.78";
        User = "p4stela";
      };
      "sato-containerlab" = {
        HostName = "sato-containerlab";
        User = "root";
      };
      "sato-dev" = {
        HostName = "sato-dev.tailac4d0.ts.net";
        User = "root";
        PreferredAuthentications = "password";
        ControlMaster = "auto";
        ControlPath = "/tmp/ssh-cm-%r@%h-%p";
        ControlPersist = "4h";
      };
    };
  };
}
