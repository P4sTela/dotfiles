{
  config,
  ...
}:

{
  programs.nh = {
    enable = true;
    # `nh darwin switch -H mac` / `nh darwin switch .#mac`
    flake = "${config.home.homeDirectory}/ghq/github.com/P4sTela/dotfiles";
  };
}
