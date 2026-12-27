# Notifications. Colours: theme.nix
{
  config,
  lib,
  osConfig,
  ...
}:
let
  inherit (config.my.theme) colors;
  font = "JetBrainsMono Nerd Font";
in
{
  config = lib.mkIf osConfig.my.desktop.hyprland.enable {
    services.mako = {
      enable = true;
      settings = {
        font = "${font} 11";
        anchor = "top-right";
        margin = "10";
        padding = "14";
        width = 360;
        border-size = 2;
        border-radius = 12;
        background-color = "#${colors.background}b8";
        text-color = "#${colors.text}";
        border-color = "#${colors.accent}cc";
        progress-color = "over #${colors.accent}59";
        default-timeout = 6000; # milliseconds
        "urgency=critical" = {
          border-color = "#${colors.critical}";
          default-timeout = 0; # stays until clicked
        };
      };
    };
  };
}
