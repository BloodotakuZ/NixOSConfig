{
  description = "NixOS flake on nixos-unstable with Hyprland + NVIDIA 580";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      nixosConfigurations.scentia = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./configuration.nix
          {
            nix.settings.experimental-features = [ "nix-command" "flakes" ];
          }
        ];
      };
    };
}
