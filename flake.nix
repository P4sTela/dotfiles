{
  description = "p4stela's dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, disko, ... }: {
    # NixOS システム設定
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

    # Home Manager 設定（standalone）
    homeConfigurations = {
      # macOS (Apple Silicon)
      mac = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.aarch64-darwin;
        modules = [ ./home/mac.nix ];
      };
    };
  };
}
