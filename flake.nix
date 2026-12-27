{
  description = "NixOS configuration for shdctx's desktop PC";

  inputs = {
    # Rolling release: the newest packages, kernels and drivers
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative disk layout (see modules/nixos/device/disk.nix)
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      inherit (nixpkgs) lib;
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      mkHost = import ./lib/mk-host.nix { inherit self inputs; };

      # Every directory in hosts/ is a device, named after the directory
      hosts = lib.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts));
    in
    {
      nixosConfigurations = lib.genAttrs hosts mkHost;

      # `nix fmt` formats every Nix file in the repository
      formatter.${system} = pkgs.nixfmt-tree;

      checks.${system} = import ./checks.nix { inherit self pkgs; };
    };
}
