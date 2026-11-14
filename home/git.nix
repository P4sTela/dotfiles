{
  ...
}:

{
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
}
