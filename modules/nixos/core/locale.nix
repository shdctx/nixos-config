{ config, lib, ... }:
{
  time.timeZone = lib.mkDefault "Europe/Berlin";

  # English system language with German formats (dates, numbers, units, paper size)
  i18n = {
    defaultLocale = lib.mkDefault "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "de_DE.UTF-8";
      LC_IDENTIFICATION = "de_DE.UTF-8";
      LC_MEASUREMENT = "de_DE.UTF-8";
      LC_MONETARY = "de_DE.UTF-8";
      LC_NAME = "de_DE.UTF-8";
      LC_NUMERIC = "de_DE.UTF-8";
      LC_PAPER = "de_DE.UTF-8";
      LC_TELEPHONE = "de_DE.UTF-8";
      LC_TIME = "de_DE.UTF-8";
    };
  };

  # German keyboard everywhere: the console, the login screen and Hyprland. A
  # device with another keyboard can set the layout in its host file.
  services.xserver.xkb.layout = lib.mkDefault "de";
  console.keyMap = lib.mkDefault config.services.xserver.xkb.layout;
}
