{
  description = "p4stela's dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      disko,
      ...
    }:
    {
      # NixOS システム設定（macOS は mise + Homebrew 管理）
      nixosConfigurations = {
        # Proxmox VM (UEFI / VirtIO, disko + nixos-anywhere)
        proxmox = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            disko.nixosModules.disko
            ./nixos/proxmox/configuration.nix
          ];
        };
      };
    };
}
