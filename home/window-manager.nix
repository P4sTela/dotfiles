{
  config,
  lib,
  ...
}:

{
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
          /bin/wait4path /nix/store && exec /bin/launchctl setenv PATH "${config.home.profileDirectory}/bin:/run/current-system/sw/bin:${config.home.homeDirectory}/.nix-profile/bin:/nix/var/nix/profiles/default/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
        ''
      ];
      RunAtLoad = true;
    };
  };
}
