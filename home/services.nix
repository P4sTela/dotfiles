{
  config,
  lib,
  pkgs,
  ...
}:

let
pueueConfig = (pkgs.formats.yaml { }).generate "pueue.yaml" (
  { shared = { }; } // config.services.pueue.settings
);
in

{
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
}
