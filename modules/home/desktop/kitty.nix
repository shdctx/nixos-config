# The terminal (SUPER + Q). Colours: theme.nix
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
    programs.kitty = {
      enable = true;
      font = {
        name = font;
        size = 11;
      };
      settings = {
        background_opacity = "0.72";
        window_padding_width = 12;
        confirm_os_window_close = 0;
        # Otherwise kitty reopens maximized, on top of the other windows
        remember_window_size = "no";
        cursor_shape = "beam";
        background = "#${colors.background}";
        foreground = "#${colors.text}";
        cursor = "#${colors.accent2}";
        selection_background = "#${colors.accent}";
        selection_foreground = "#${colors.background}";
        url_color = "#${colors.accent2}";
        color0 = "#${colors.surface}";
        color8 = "#${colors.muted}";
        color1 = "#${colors.critical}";
        color9 = "#f87171";
        color2 = "#34d399";
        color10 = "#6ee7b7";
        color3 = "#${colors.warning}";
        color11 = "#fbbf24";
        color4 = "#${colors.accent}";
        color12 = "#60a5fa";
        color5 = "#818cf8";
        color13 = "#a5b4fc";
        color6 = "#${colors.accent2}";
        color14 = "#7dd3fc";
        color7 = "#${colors.text}";
        color15 = "#ffffff";
      };
    };
  };
}
