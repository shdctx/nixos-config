# Remote desktop.
# Find package and option names at https://search.nixos.org
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.remote-desktop.enable = lib.mkEnableOption "remote desktop tools";

  config = lib.mkIf config.my.remote-desktop.enable {
    environment.systemPackages = with pkgs; [
      rustdesk
    ];

    services.sunshine = {
      enable = true;
      autoStart = true;
      capSysAdmin = true; # needed to capture the screen under Hyprland
      openFirewall = true;
      # Capture directly from Hyprland. Otherwise Sunshine first asks which
      # screen to share, and waits forever while the PC is locked.
      settings.capture = "wlr";
    };
  };
}
