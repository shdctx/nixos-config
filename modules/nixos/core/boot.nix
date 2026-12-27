{ lib, pkgs, ... }:
{
  boot = {
    # A device can choose another kernel in its host file
    kernelPackages = lib.mkDefault pkgs.linuxPackages_zen;

    loader = {
      systemd-boot = {
        enable = lib.mkDefault true;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
    };
  };

  # Compressed swap in RAM
  zramSwap.enable = true;
}
