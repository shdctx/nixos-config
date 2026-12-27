{ config, lib, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # Rename existing files that would be overwritten instead of failing
    backupFileExtension = "backup";

    users.${config.mainUser} = {
      imports = [
        ../../home
        ../../../users/${config.mainUser}.nix
      ];

      # Each device keeps the release it was first installed with
      home.stateVersion = lib.mkDefault config.system.stateVersion;
    };
  };
}
