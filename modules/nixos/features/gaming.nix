# Games, launchers and gaming tools.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.gaming.enable = lib.mkEnableOption "gaming apps";

  config = lib.mkIf config.features.gaming.enable {
    environment.systemPackages = with pkgs; [
      mangohud # FPS and performance overlay
    ];

    programs.steam.enable = true;
  };
}
