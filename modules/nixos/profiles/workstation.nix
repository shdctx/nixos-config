# The usual setup for a desktop PC or laptop. A device can still turn single
# parts off in its host file, for example: features.office.enable = false;
{ config, lib, ... }:
{
  options.profiles.workstation.enable = lib.mkEnableOption "the usual desktop and everyday apps";

  config = lib.mkIf config.profiles.workstation.enable {
    desktop.hyprland.enable = lib.mkDefault true;

    features = {
      audio.enable = lib.mkDefault true;
      browser.enable = lib.mkDefault true;
      communication.enable = lib.mkDefault true;
      development.enable = lib.mkDefault true;
      media.enable = lib.mkDefault true;
      office.enable = lib.mkDefault true;
    };
  };
}
