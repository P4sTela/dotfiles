{
  pkgs,
  config,
  lib,
  ...
}:

let
  pueueConfig = (pkgs.formats.yaml { }).generate "pueue.yaml" (
    { shared = { }; } // config.services.pueue.settings
  );

  # PATH の前置き。.zshenv / .zprofile の両方から同じ配列を組み立てる。
  # 順序 = bun → ~/.local/bin → nix profile → nix default profile。
  pathPrefix = lib.concatStringsSep " " [
    "\"$HOME/.bun/bin\""
    "\"$HOME/.local/bin\""
    "\"$HOME/.nix-profile/bin\""
    "\"/nix/var/nix/profiles/default/bin\""
  ];
in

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

    # Homebrew がインストールする zsh 補完 (例: fastfetch) を compinit 前に fpath へ追加
    completionInit = ''
      fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
      autoload -U compinit && compinit
    '';

    shellAliases = {
      ls = "eza";
      la = "eza -la";
      cat = "bat";
    };

    # cargo/rustup が実際に使われているため、環境変数として引き継ぐ
    envExtra = ''
      . "$HOME/.cargo/env"

      # PATH の前置きは login/non-login で同じ順序になるよう .zshenv と
      # .zprofile の両方で適用する（/etc/zprofile の path_helper が
      # システムの PATH を組み直すため、片方だけでは順序が変わる）。
      typeset -U path PATH
      path=(${pathPrefix} $path)
      export PATH
    '';

    # home-manager は zsh 有効時に .zprofile も生成するため、
    # Homebrew インストーラーが入れていた shellenv をここに移植する。
    # brew shellenv は PATH を前置きするので、PATH の組み直しはその後で行う。
    profileExtra = ''
      eval "$(/opt/homebrew/bin/brew shellenv)"

      typeset -U path PATH
      path=(${pathPrefix} $path)
      export PATH
    '';

    initContent = ''
      # 対話シェルで # コメントを有効化
      setopt interactive_comments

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

  # pueue: CLI プロセススケジューラ/マネージャ。
  # home-manager の services.pueue は macOS では launchd.agents.pueued を生成し、
  # pueue パッケージのインストールと pueued デーモンの自動起動を行う。
  services.pueue.enable = true;

  # macOS の表示名を `sh` から `pueued` にする。
  # Nix store 待機は内側に残し、起動タイミングの意味を維持する。
  launchd.agents.pueued = {
    waitForNixStore = false;
    config.ProgramArguments = lib.mkForce [
      "/bin/sh"
      "-c"
      "/bin/wait4path /nix/store && exec ${config.services.pueue.package}/bin/pueued -v -c ${pueueConfig}"
    ];
  };

  # ステータスバーは simple-bar（Übersicht ウィジェット）を使用。
  # SketchyBar の自作設定・フォント配備は廃止。

  # Übersichtをログイン時に起動（simple-barの実行基盤）。
  # Rift+sketchybar移行に伴い停止（2026-10-10）。widget類は残してある。
  launchd.agents.uebersicht = {
    enable = false;
    config = {
      ProgramArguments = [
        "/usr/bin/open"
        "-g"
        "-a"
        "/Applications/Übersicht.app"
      ];
      RunAtLoad = true;
    };
  };

  # AeroSpace: i3-like tiling window manager (launchd 管理)
  programs.aerospace = {
    enable = false;
    launchd.enable = true; # ログイン時自動起動 + クラッシュ時再起動

    settings = {
      "config-version" = 2;

      # VLive本体と既存GUI Spikeは操作窓も含め自動floatingにする。
      # ターミナル等のタイトルにパスが含まれる場合を避け、固有タイトルに限定。
      on-window-detected = [
        {
          "if".window-title-regex-substring =
            "^(VLive-Player( — .*)?|SPIKE SONG (OUTPUT [0-9]+|SETLIST CONTROL)|S8 OUTPUT( — GStreamer glimagesink| SETUP)|S2 (OUTPUT \\(no decorations, DELL screen\\)|MAIN \\(this is the main window\\))|S3: gstreamer_iced local file)$";
          run = "layout floating";
        }
      ];

      # モニタ切り替え時にマウスカーソルを追従（標準設定）
      "on-focused-monitor-changed" = [ "move-mouse monitor-lazy-center" ];

      # simple-bar（Übersicht）をフォーカス変更時に更新
      "on-focus-changed" = [
        "exec-and-forget osascript -e 'tell application id \"tracesOf.Uebersicht\" to refresh widget id \"simple-bar-index-jsx\"'"
      ];

      # ワークスペース切替時に simple-bar（Übersicht）を更新
      "exec-on-workspace-change" = [
        "/bin/zsh"
        "-c"
        "/usr/bin/osascript -e 'tell application id \"tracesOf.Uebersicht\" to refresh widget id \"simple-bar-index-jsx\"'"
      ];

      # ワークスペース→モニタ割り当て: 内蔵(main)に1〜6 / JAPANNEXT(副)に7〜9
      workspace-to-monitor-force-assignment = {
        "1" = "main";
        "2" = "main";
        "3" = "main";
        "4" = "main";
        "5" = "main";
        "6" = "main";
        "7" = "secondary"; # JAPANNEXT MNT（副モニタ）
        "8" = "secondary";
        "9" = "secondary";
      };

      # 窓の隙間
      gaps = {
        inner.horizontal = 6;
        inner.vertical = 6;
        outer.left = 6;
        outer.bottom = 6;
        # メイン画面はmacOSの自動非表示メニューバー安全領域(38pt)を別途持つため0。
        # 副モニタはsimple-barの標準高さ(34pt)分を確保する。
        outer.top = [
          { monitor.main = 0; }
          34
        ];
        outer.right = 6;
      };

      # メインモード：主要キーバインド（デフォルト config 相当、ワークスペースは1〜9）
      mode.main.binding = {
        "alt-slash" = "layout tiles horizontal vertical";
        "alt-comma" = "layout accordion horizontal vertical";
        "alt-h" = "focus left";
        "alt-j" = "focus down";
        "alt-k" = "focus up";
        "alt-l" = "focus right";
        "alt-shift-h" = "move left";
        "alt-shift-j" = "move down";
        "alt-shift-k" = "move up";
        "alt-shift-l" = "move right";
        "alt-minus" = "resize smart -50";
        "alt-equal" = "resize smart +50";
        "alt-1" = "workspace 1";
        "alt-2" = "workspace 2";
        "alt-3" = "workspace 3";
        "alt-4" = "workspace 4";
        "alt-5" = "workspace 5";
        "alt-6" = "workspace 6";
        "alt-7" = "workspace 7";
        "alt-8" = "workspace 8";
        "alt-9" = "workspace 9";
        "alt-shift-1" = "move-node-to-workspace 1";
        "alt-shift-2" = "move-node-to-workspace 2";
        "alt-shift-3" = "move-node-to-workspace 3";
        "alt-shift-4" = "move-node-to-workspace 4";
        "alt-shift-5" = "move-node-to-workspace 5";
        "alt-shift-6" = "move-node-to-workspace 6";
        "alt-shift-7" = "move-node-to-workspace 7";
        "alt-shift-8" = "move-node-to-workspace 8";
        "alt-shift-9" = "move-node-to-workspace 9";
        "alt-tab" = "workspace-back-and-forth";
        "alt-shift-tab" = "move-workspace-to-monitor --wrap-around next";
        "alt-space" = "fullscreen";
        "alt-shift-semicolon" = "mode service";
      };

      # サービスモード (alt+shift+; で入る)
      mode.service.binding = {
        esc = [
          "reload-config"
          "mode main"
        ];
        r = [
          "flatten-workspace-tree"
          "mode main"
        ];
        f = [
          "layout floating tiling"
          "mode main"
        ];
        backspace = [
          "close-all-windows-but-current"
          "mode main"
        ];
        "alt-shift-h" = [
          "join-with left"
          "mode main"
        ];
        "alt-shift-j" = [
          "join-with down"
          "mode main"
        ];
        "alt-shift-k" = [
          "join-with up"
          "mode main"
        ];
        "alt-shift-l" = [
          "join-with right"
          "mode main"
        ];
      };
    };
  };

  launchd.agents.aerospace = lib.mkIf config.programs.aerospace.enable {
    waitForNixStore = false;
    config = {
      Program = lib.mkForce "/bin/sh";
      ProgramArguments = lib.mkForce [
        "-c"
        "/bin/wait4path /nix/store && exec ${config.programs.aerospace.package}/Applications/AeroSpace.app/Contents/MacOS/AeroSpace"
      ];
    };
  };

  # Rift: Homebrew 完全管理（brew install acsandmann/tap/rift → brew services start）。
  # バイナリ・常駐サービス・設定(~/.config/rift/config.toml)のすべてがbrew/素のファイルで、
  # home-manager は何も管理しない。nix側で launchd agent を作ると TCC が /bin/sh -c
  # ラッパ経由の実体と許可エントリを突き合わせられず無限に権限を要求した（2026-10-05実測）。
  # brewは安定パス /opt/homebrew/opt/rift/bin/rift を直接起動するのでこの問題がない。
  # 設定のバックアップは ~/.config/rift/ 自体と vault の比較ページに依存。

  # ログイン時に launchctl ドメインの PATH に Nix の bin を設定するエージェント。
  # 注: Spotlight/Dock 経由で起動する GUI アプリはこれを継承しない。
  # GUI アプリに PATH を通すには `sudo launchctl config user path ...` が必要 (README 参照)。
  launchd.agents.setNixPath = {
    enable = true;
    waitForNixStore = false;
    config = {
      ProgramArguments = lib.mkForce [
        "/bin/sh"
        "-c"
        ''
          /bin/wait4path /nix/store && exec /bin/launchctl setenv PATH "${config.home.homeDirectory}/.nix-profile/bin:/nix/var/nix/profiles/default/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
        ''
      ];
      RunAtLoad = true;
    };
  };

  programs.home-manager.enable = true;
}
