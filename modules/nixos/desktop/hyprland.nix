# System side of the Hyprland desktop. The per-user side (keybindings, bar,
# terminal, ...) is in modules/home/desktop/.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  startHyprland = lib.getExe' config.programs.hyprland.package "start-hyprland";
in
{
  options.my.desktop.hyprland.enable = lib.mkEnableOption "the Hyprland desktop";

  config = lib.mkIf config.my.desktop.hyprland.enable {
    programs.hyprland = {
      enable = true;
      # nixpkgs' prebuilt Hyprland is built with UWSM support. Matching it lets
      # Hyprland be downloaded from the binary cache instead of compiled
      # locally. It only adds a "Hyprland (UWSM)" entry to the login menu.
      withUWSM = true;
    };

    # After booting, the PC logs in by itself and goes straight to the desktop,
    # which starts locked: background services such as Sunshine already run
    # behind the lock screen. If the lock screen crashes, the desktop stays
    # locked. Logging out leads to a normal text login (F3 picks a session).
    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings.initial_session = {
        user = config.my.user.name;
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
        nerd-fonts.jetbrains-mono # desktop font, with the icons in Waybar
      ];
    };
  };
}
