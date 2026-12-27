{ config, inputs, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # Rename existing files that would be overwritten instead of failing
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs; };

    users.${config.mainUser}.imports = [
      ../../home
      ../../../users/${config.mainUser}.nix
    ];
  };
}
