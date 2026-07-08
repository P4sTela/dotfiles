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
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
    # pure-preset (`starship preset pure-preset`) をベースに、
    # directory だけ省略しないようカスタマイズ
    settings = {
      format = "$username$hostname$directory$git_branch$git_state$git_status$cmd_duration$line_break$python$character";

      directory = {
        style = "blue";
        truncation_length = 0;
        truncate_to_repo = false;
      };

      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
        vimcmd_symbol = "[❮](green)";
      };

      git_branch = {
        format = "[$branch]($style)";
        style = "bright-black";
      };

      git_status = {
        format = "[[(*$conflicted$untracked$modified$staged$renamed$deleted)](218) ($ahead_behind$stashed)]($style)";
        style = "cyan";
        conflicted = "​";
        untracked = "​";
        modified = "​";
        staged = "​";
        renamed = "​";
        deleted = "​";
        stashed = "≡";
      };

      git_state = {
        format = ''\([$state( $progress_current/$progress_total)]($style)\) '';
        style = "bright-black";
      };

      cmd_duration = {
        format = "[$duration]($style) ";
        style = "yellow";
      };

      python = {
        format = "[$virtualenv]($style) ";
        style = "bright-black";
        detect_extensions = [ ];
        detect_files = [ ];
      };
    };
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    enableCompletion = true;

    shellAliases = {
      ls = "eza";
      la = "eza -la";
      cat = "bat";
    };

    # cargo/rustup が実際に使われているため、環境変数として引き継ぐ
    envExtra = ''
      . "$HOME/.cargo/env"
    '';

    # home-manager は zsh 有効時に .zprofile も生成するため、
    # Homebrew インストーラーが入れていた shellenv をここに移植する
    profileExtra = ''
      eval "$(/opt/homebrew/bin/brew shellenv)"
    '';

    initContent = ''
      # Load secrets from local file (not tracked in git)
      if [ -f ~/.secrets ]; then
        source ~/.secrets
      fi

      # OrbStack
      source ~/.orbstack/shell/init.zsh 2>/dev/null || :
    '';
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
