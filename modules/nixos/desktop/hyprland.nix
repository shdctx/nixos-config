# System side of the Hyprland desktop. The per-user side (keybindings, bar,
# terminal, ...) is in modules/home/desktop/.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.desktop.hyprland;
  startHyprland = lib.getExe' config.programs.hyprland.package "start-hyprland";
in
{
  options.desktop.hyprland = {
    enable = lib.mkEnableOption "the Hyprland desktop";

    autoLogin = lib.mkEnableOption "" // {
      description = "Whether to log in by itself after booting and start locked.";
    };

    monitors = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "DP-1"
        "HDMI-A-1"
      ];
      description = ''
        Monitor names (see `hyprctl monitors`), main one first. Each gets its
        own workspaces: up to five, or fewer with three or more monitors. If
        empty, workspaces open on whichever monitor is in use.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    programs.hyprland.enable = true;

    # With autoLogin, the device goes straight to the desktop after booting,
    # which starts locked: background services such as Sunshine already run
    # behind the lock screen. If the lock screen crashes, the desktop stays
    # locked. Without it, or after logging out, there's a normal text login.
    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings.initial_session = lib.mkIf cfg.autoLogin {
        user = config.mainUser;
        command = "${startHyprland} -- --locked-cmd ${lib.getExe pkgs.hyprlock}";
      };
      settings.default_session.command = lib.concatStringsSep " " [
        (lib.getExe pkgs.tuigreet)
        "--time"
        "--remember"
        "--remember-session"
        "--asterisks"
        "--sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
        "--cmd ${startHyprland}"
      ];
    };

    # Lock screen, allowed to check passwords (looks: modules/home/desktop/)
    environment.systemPackages = [ pkgs.hyprlock ];
    security.pam.services.hyprlock = { };

    # File picker dialogs for apps that use portals (browsers, Electron, Flatpak)
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

    # Run Electron and Chromium apps natively on Wayland
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    security.polkit.enable = true;
    programs.dconf.enable = true; # settings storage for GTK apps

    fonts = {
      enableDefaultPackages = true;
      packages = with pkgs; [
        noto-fonts
        noto-fonts-color-emoji
        nerd-fonts.jetbrains-mono # desktop font (see theme.nix), with the icons in Waybar
      ];
    };
  };
}
