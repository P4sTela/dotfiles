{
  config,
  lib,
  ...
}:

{
  # ログイン時に launchctl ドメインの PATH に Nix の bin を設定するエージェント。
  # Phase 5 で nix を撤去したら不要になる。GUI アプリに PATH を通す方法は
  # README の `sudo launchctl config user path ...` に置き換える。
  # 注: Spotlight/Dock 経由で起動する GUI アプリは launchd agent の
  # setenv を継承しないため、GUI 向け PATH は上記の user path で設定する。
  launchd.agents.setNixPath = {
    enable = true;
    waitForNixStore = false;
    config = {
      ProgramArguments = lib.mkForce [
        "/bin/sh"
        "-c"
        ''
          /bin/wait4path /nix/store && exec /bin/launchctl setenv PATH "${config.home.profileDirectory}/bin:/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
        ''
      ];
      RunAtLoad = true;
    };
  };
}
