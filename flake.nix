{
  description = "my nixos configuration flake";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stock3env = {
      url = "git+ssh://git@gitlab.boerse-go.de:2022/dev/stock3env?ref=nix-integration";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, noctalia, stock3env, ... }:
    let
      pkgs-unstable = import nixpkgs-unstable {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
    in {
    nixosConfigurations.nixos-TP-p15v = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [ 
          ./hosts/nixos-TP-p15v/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.extraSpecialArgs = { inherit pkgs-unstable; };
          }
        ];
    };
    nixosConfigurations.nixos-fw13 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit pkgs-unstable noctalia; };
      modules = [
        ./hosts/nixos-fw13/configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.extraSpecialArgs = { inherit pkgs-unstable noctalia; };
        }
      ];
    };
    nixosConfigurations.nixos-TP-t14g6 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit pkgs-unstable noctalia stock3env; };
      modules = [
        ./hosts/nixos-TP-t14g6/configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.extraSpecialArgs = { inherit pkgs-unstable noctalia; };
        }
      ];
    };
    nixosConfigurations.tower01 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit pkgs-unstable noctalia; };
      modules = [
        ./hosts/tower01/configuration.nix
        home-manager.nixosModules.home-manager
        { home-manager.extraSpecialArgs = { inherit pkgs-unstable noctalia; }; }
      ];
    };

    # VMs
    nixosConfigurations.mnextcloud01 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./hosts/vms/mnextcloud01/configuration.nix
      ];
    };

    nixosConfigurations.dawarich01 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./hosts/vms/dawarich01/configuration.nix
      ];
    };

    nixosConfigurations.git01 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./hosts/vms/git01/configuration.nix
      ];
    };

    nixosConfigurations.immich01 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit pkgs-unstable nixpkgs-unstable; };
      modules = [
        ./hosts/vms/immich01/configuration.nix
      ];
    };

    # HTPC
    nixosConfigurations.mhtpc01 = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit pkgs-unstable noctalia; };
      modules = [
        ./hosts/mhtpc01/configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.extraSpecialArgs = { inherit pkgs-unstable noctalia; };
        }
      ];
    };
  };
}
