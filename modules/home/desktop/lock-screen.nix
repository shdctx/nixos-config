# The lock screen. SUPER + L locks by hand, and a device always locks before it
# sleeps. With autoLogin it also starts locked (see
# modules/nixos/desktop/hyprland.nix).
{
  config,
  lib,
  osConfig,
  ...
}:
let
  inherit (config.theme) colors font wallpaper;
in
{
  config = lib.mkIf osConfig.desktop.hyprland.enable {
    # Holds back sleep until the screen is locked. Not needed on devices that
    # never sleep.
    services.hypridle = {
      enable = !osConfig.device.alwaysOn.enable;
      settings.general.before_sleep_cmd = "pidof hyprlock || hyprlock";
    };

    programs.hyprlock = {
      enable = true;
      # Installed by the NixOS module, together with the permission to check
      # passwords
      package = null;

      settings = {
        general = {
          hide_cursor = true;
          ignore_empty_input = true;
        };

        background = [
          {
            monitor = "";
            path = "${wallpaper}";
            blur_passes = 2;
            brightness = 0.7;
          }
        ];

        label = [
          {
            monitor = "";
            text = "$TIME";
            color = "rgb(${colors.text})";
            font_size = 110;
            font_family = font;
            position = "0, 180";
            halign = "center";
            valign = "center";
          }
          {
            monitor = "";
            text = ''cmd[update:60000] LC_TIME=C date +"%A, %-d %B"'';
            color = "rgb(${colors.accent2})";
            font_size = 22;
            font_family = font;
            position = "0, 80";
            halign = "center";
            valign = "center";
          }
        ];

        input-field = [
          {
            monitor = "";
            size = "320, 56";
            position = "0, -60";
            halign = "center";
            valign = "center";
            rounding = 16;
            outline_thickness = 2;
            outer_color = "rgb(${colors.accent}) rgb(${colors.accent2}) 45deg";
            inner_color = "rgba(${colors.background}b3)";
            font_color = "rgb(${colors.text})";
            check_color = "rgb(${colors.accent2})";
            fail_color = "rgb(${colors.critical})";
            capslock_color = "rgb(${colors.warning})";
            fade_on_empty = false;
            placeholder_text = "Password";
            fail_text = "Wrong password ($ATTEMPTS)";
          }
        ];
      };
    };
  };
}
