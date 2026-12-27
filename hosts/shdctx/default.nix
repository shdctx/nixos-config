# Control panel for the desktop PC: switch components on or off here.
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
  ];

  mainUser = "shdctx";

  # What the hardware is and how it behaves (modules/nixos/device)
  device = {
    cpu.amd.enable = true;
    gpu.amd.enable = true;
    bluetooth.enable = true;
    alwaysOn.enable = true; # never sleep, so Moonlight can always connect
  };

  desktop.hyprland = {
    enable = true;
    autoLogin = true; # starts locked
    # Workspaces 1-5 are on the first monitor, 6-10 on the second
    monitors = [
      "DP-2"
      "DP-3"
    ];
  };

  # App groups. Add the apps themselves in modules/nixos/features/<group>.nix
  features = {
    browser.enable = true;
    communication.enable = true;
    cybersecurity.enable = true;
    development.enable = true;
    gaming.enable = true;
    media.enable = true;
    office.enable = true;
    remoteDesktop.enable = true;
    virtualization.enable = false;
    vpn.enable = true;

    # Pull this repository on every boot and build it for the next boot
    autoUpdate.enable = true;
  };

  # Check the btrfs file system for errors once a month
  services.btrfs.autoScrub.enable = true;

  # The NixOS release this PC was first installed with. Leave it unchanged,
  # even after updates: https://nixos.org/manual/nixos/unstable/options#opt-system.stateVersion
  system.stateVersion = "26.11";
}
