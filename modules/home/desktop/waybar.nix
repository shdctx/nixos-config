# The bar at the top. Its look is in waybar.css, the colours in theme.nix.
{
  config,
  lib,
  osConfig,
  ...
}:
let
  # Makes the colours from theme.nix available in waybar.css as @accent etc.
  cssColors = lib.concatStrings (
    lib.mapAttrsToList (name: hex: "@define-color ${name} #${hex};\n") config.my.theme.colors
  );
in
{
  config = lib.mkIf osConfig.my.desktop.hyprland.enable {
    programs.waybar = {
      enable = true;
      systemd.enable = true;
      style = cssColors + builtins.readFile ./waybar.css;

      settings.main = {
        layer = "top";
        position = "top";
        margin-top = 8;
        margin-left = 10;
        margin-right = 10;
        spacing = 6;

        modules-left = [
          "hyprland/workspaces"
          "hyprland/window"
        ];
        modules-center = [ "clock" ];
        modules-right = [
          "tray"
          "pulseaudio"
          "network"
          "cpu"
          "memory"
        ];

        "hyprland/workspaces".persistent-workspaces."*" = 5;
        "hyprland/window" = {
          max-length = 60;
          separate-outputs = true;
        };
        clock = {
          format = "{:%H:%M   %a %d.%m.}";
          tooltip-format = "<tt>{calendar}</tt>";
        };
        tray.spacing = 10;
        pulseaudio = {
          format = "{icon}  {volume}%";
          format-muted = "󰝟  muted";
          format-icons.default = [
            "󰕿"
            "󰖀"
            "󰕾"
          ];
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };
        network = {
          format-ethernet = "󰈀  {ifname}";
          format-wifi = "󰖩  {essid}";
          format-disconnected = "󰖪  offline";
          tooltip-format = "{ifname}: {ipaddr}";
        };
        cpu.format = "󰻠  {usage}%";
        memory.format = "󰍛  {percentage}%";
      };
    };
  };
}
