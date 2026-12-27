# The look of the desktop: dark, blue accents, partly transparent.
# Colours and the font are defined once here and used by Hyprland, Waybar, kitty, fuzzel,
# mako and the lock screen. Change them here to restyle everything.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  inherit (config.theme) colors;
in
{
  options.theme = {
    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      description = "Colours as six hex digits, without the leading #.";
    };

    font = lib.mkOption {
      type = lib.types.str;
      description = "Font for the desktop. Its package is in modules/nixos/desktop/hyprland.nix.";
    };

    wallpaper = lib.mkOption {
      type = lib.types.path;
      description = "Wallpaper for the desktop and the lock screen.";
    };
  };

  config = lib.mkIf osConfig.desktop.hyprland.enable {
    theme = {
      colors = {
        background = "0b0f17"; # windows, bar, menus
        surface = "161d2b"; # raised parts: buttons, selections
        text = "dbe6f6";
        muted = "7b8ba5"; # less important text, inactive borders
        accent = "3b82f6"; # blue
        accent2 = "38bdf8"; # lighter blue, second colour of gradients
        warning = "f59e0b";
        critical = "ef4444";
      };

      font = "JetBrainsMono Nerd Font";

      # A dark blue gradient, drawn while building. To use your own picture,
      # put it next to this file and write: wallpaper = ./my-picture.png;
      wallpaper = lib.mkDefault (
        pkgs.runCommandLocal "wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
          magick -size 960x540 xc:'#${colors.background}' \
            \( -size 960x540 radial-gradient:'#${colors.accent}'-black -distort SRT '480,270 1.1 0 150,520' \
               -evaluate multiply 0.45 \) -compose screen -composite \
            \( -size 960x540 radial-gradient:'#${colors.accent2}'-black -distort SRT '480,270 0.8 0 860,20' \
               -evaluate multiply 0.28 \) -compose screen -composite \
            -blur 0x30 -resize 3840x2160 -attenuate 0.04 +noise Gaussian -depth 8 $out
        ''
      );
    };

    services.hyprpaper = {
      enable = true;
      settings = {
        splash = false;
        wallpaper = [
          {
            monitor = ""; # all monitors
            path = "${config.theme.wallpaper}";
          }
        ];
      };
    };

    # Dark mode for GTK apps, and for apps and websites that ask the system
    gtk = {
      enable = true;
      theme = {
        name = "adw-gtk3-dark";
        package = pkgs.adw-gtk3;
      };
      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme;
      };
    };
    dconf.settings."org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      accent-color = "blue";
    };

    home.pointerCursor = {
      enable = true;
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
      gtk.enable = true;
    };
  };
}
