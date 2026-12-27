# Per-user side of Hyprland itself. The programs around it have their own files
# next to this one, and theme.nix has the colours and wallpaper. The system side
# is in modules/nixos/desktop/hyprland.nix.
{
  config,
  lib,
  osConfig,
  ...
}:
let
  inherit (config.theme) colors;
in
{
  config = lib.mkIf osConfig.desktop.hyprland.enable {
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
        content = "return ${lib.generators.toLua { } osConfig.desktop.hyprland.monitors}";
      };

      # The keyboard layout from modules/nixos/core/locale.nix, for hyprland.lua
      extraLuaFiles.keyboard = {
        autoLoad = false;
        content = "return ${lib.generators.toLua { } osConfig.services.xserver.xkb.layout}";
      };

      # Give services started with the session (Waybar, portals, ...) the full
      # session environment
      systemd.variables = [ "--all" ];
    };

    services.hyprpolkitagent.enable = true; # password prompts for admin actions
  };
}
