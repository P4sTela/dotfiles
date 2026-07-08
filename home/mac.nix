{ pkgs, config, ... }:

{
  home.stateVersion = "25.11";

  home.username = "p4stela";
  home.homeDirectory = "/Users/p4stela";

  home.packages = with pkgs; [
    gh
    ghq
    lazygit
    fzf
    ripgrep
    eza
    bat
    btop
    nodejs_24
    neovim
    uv
    bun
    ni
    aria2
    fd
    tree
    wget
    nil
    nixd
    nixfmt

    # Mac-specific packages
    ffmpeg
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      # Nix の環境変数と PATH を設定
      # fish には zsh/bash の path_helper に相当する仕組みがなく、
      # Nix インストーラーも /etc/paths.d ではなく zsh/bash 向けにしか
      # PATH を設定しないため、fish では明示的な source が必要
      if test -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
        source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
      end

      set -g fish_greeting

      # Load secrets from local file (not tracked in git)
      if test -f ~/.secrets
        source ~/.secrets
      end

      # Homebrew
      eval (/opt/homebrew/bin/brew shellenv)
      if test -d /opt/homebrew/share/fish/vendor_completions.d
        contains /opt/homebrew/share/fish/vendor_completions.d $fish_complete_path
        or set -p fish_complete_path /opt/homebrew/share/fish/vendor_completions.d
      end

      # OrbStack
      source ~/.orbstack/shell/init2.fish 2>/dev/null || :
    '';
    shellAliases = {
      ls = "eza";
      cat = "bat";
    };
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
    signing = {
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJFS7QAGA/JK7Orgdp88AC9Fc4vInaLItBNASgPvDPLA";
      signByDefault = true;
    };
    settings = {
      user = {
        name = "P4sTela";
        email = "hello@p4stela.net";
      };
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      pull.rebase = true;
      gpg.format = "ssh";
      # 1Password SSH signing (macOS)
      "gpg \"ssh\"".program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
    };
  };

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
        HostName = "sato-dev.tailac4d0.ts.net";
        User = "root";
        PreferredAuthentications = "password";
        ControlMaster = "auto";
        ControlPath = "/tmp/ssh-cm-%r@%h-%p";
        ControlPersist = "4h";
      };
    };
  };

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

  programs.home-manager.enable = true;
}
