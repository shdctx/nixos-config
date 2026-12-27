# Control panel for the desktop PC: switch components on or off here. The
# options are defined in modules/nixos, in the folder of the same name.
{
  imports = [ ./hardware-configuration.nix ];

  mainUser = "shdctx";

  # Hyprland and everyday apps
  profiles.workstation.enable = true;

  # What the hardware is and how it behaves
  device = {
    # Installing ERASES this whole disk. It's a placeholder on purpose, so that
    # installing stops until you choose one: ls -l /dev/disk/by-id/
    disk = "/dev/disk/by-id/CHANGE-ME";
    cpu.amd.enable = true;
    gpu.amd.enable = true;
    bluetooth.enable = true;
    secureBoot.enable = true; # finish the setup as described in the README
    alwaysOn.enable = true; # never sleep, so Moonlight can always connect
  };

  desktop.hyprland = {
    autoLogin = true; # starts locked
    # Workspaces 1-5 are on the first monitor, 6-10 on the second
    monitors = [
      "DP-2"
      "DP-3"
    ];
  };

  # On top of the profile. Add apps in modules/nixos/features/<group>.nix
  features = {
    cybersecurity.enable = true;
    gaming.enable = true;
    remoteDesktop.enable = true;
    vpn.enable = true;

    # Pull this repository on every boot and build it for the next boot
    autoUpdate.enable = true;
  };

  # The NixOS release this PC was first installed with. Leave it unchanged,
  # even after updates: https://nixos.org/manual/nixos/unstable/options#opt-system.stateVersion
  system.stateVersion = "26.11";
}
