# Per-user side of the Hyprland desktop: config, terminal, launcher and
# notifications. Next to it: theme.nix (colours, wallpaper), waybar.nix (bar)
# and lock-screen.nix. The system side is in modules/nixos/desktop/hyprland.nix.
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
    wayland.windowManager.hyprland = {
      enable = true;
      # Hyprland itself is installed by the NixOS module
      package = null;
      portalPackage = null;

      configType = "lua";
      # Your settings, keybindings and autostart: edit ./hyprland.lua
      # (it ends up in ~/.config/hypr/settings.lua)
      extraLuaFiles.settings = ./hyprland.lua;
      # The colours from theme.nix, for hyprland.lua
      extraLuaFiles.theme = {
        autoLoad = false;
        content = "return ${lib.generators.toLua { } colors}";
      };
      # The monitor names from the host file, for hyprland.lua
      extraLuaFiles.monitors = {
        autoLoad = false;
        content = "return ${lib.generators.toLua { } osConfig.my.desktop.hyprland.monitors}";
      };

      # Give services started with the session (Waybar, portals, ...) the full
      # session environment
      systemd.variables = [ "--all" ];
    };

    # Terminal (SUPER + Q)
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

    # App launcher (SUPER + R)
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

    # Notifications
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

    services.hyprpolkitagent.enable = true; # password prompts for admin actions
  };
}
