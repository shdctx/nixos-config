{ config, lib, ... }:
{
  options.my.user.name = lib.mkOption {
    type = lib.types.str;
    description = "Name of the main user account.";
  };

  # The password isn't set here. Set it after nixos-install and BEFORE the first
  # restart, otherwise you can't get past the lock screen:
  #   sudo nixos-enter --root /mnt -c 'passwd shdctx'
  config.users.users.${config.my.user.name} = {
    isNormalUser = true;
    extraGroups = [
      "wheel" # sudo
      "networkmanager"
    ];
  };
}
