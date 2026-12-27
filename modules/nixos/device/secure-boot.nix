# Secure Boot: the firmware only starts a boot loader signed with this device's own
# key, and the boot loader only starts unchanged kernels. Replaces systemd-boot with
# Limine, because NixOS can sign that by itself.
#
# The key is created on the device during the first build. Turning this on is safe
# before the firmware knows the key; the README explains how to finish the setup.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.device.secureBoot.enable = lib.mkEnableOption "a signed boot loader for Secure Boot";

  config = lib.mkIf config.device.secureBoot.enable {
    boot.loader = {
      systemd-boot.enable = false;
      limine = {
        enable = true;
        maxGenerations = 10;
        secureBoot = {
          enable = true;
          autoGenerateKeys = true;
        };
      };
    };

    environment.systemPackages = [ pkgs.sbctl ]; # manages the keys
  };
}
