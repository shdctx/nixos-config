# The app launcher (SUPER + R). Colours: theme.nix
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
    programs.fuzzel = {
      enable = true;
      settings = {
        main = {
          font = "${font}:size=12";
          icon-theme = "Papirus-Dark";
          prompt = "'❯ '";
          width = 38;
          lines = 9;
          horizontal-pad = 22;
          vertical-pad = 18;
          inner-pad = 10;
          line-height = 24;
        };
        border = {
          width = 2;
          radius = 14;
        };
        # The last two digits are the opacity
        colors = {
          background = "${colors.background}b8";
          text = "${colors.text}ff";
          input = "${colors.text}ff";
          prompt = "${colors.accent2}ff";
          match = "${colors.accent2}ff";
          selection = "${colors.accent}59";
          selection-text = "ffffffff";
          selection-match = "${colors.accent2}ff";
          border = "${colors.accent}cc";
        };
      };
    };
  };
}
