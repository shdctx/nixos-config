# nixos-config

NixOS and Home Manager configuration for my devices.

Shared modules describe what is **possible**. Each device has one short file that
says what it **uses**.

- [How it works](#how-it-works)
- [Apply a change](#apply-a-change)
- [Examples](#examples)
- [All switches](#all-switches)
- [Add a device](#add-a-device)
- [Install a device](#install-a-device)
- [Turn on Secure Boot](#turn-on-secure-boot)
- [Updates and undoing them](#updates-and-undoing-them)

## How it works

```text
hosts/<device>/       what one device uses: start here
users/<user>.nix      personal settings, the same on every device
modules/nixos/
  core/               always on: boot, network, language, user
  device/             device.*    hardware and disk
  desktop/            desktop.*   Hyprland
  features/           features.*  app groups, automatic updates
  profiles/           profiles.*  sets of the above
modules/home/         the look and programs of the desktop
```

Three rules explain the rest:

1. **The path tells you the switch.** `features.gaming.enable` is defined in
   `modules/nixos/features/gaming.nix`.
2. **New files are found automatically.** Every `.nix` file in `modules/` is
   loaded, and every folder in `hosts/` is a device. Nix only sees files that git
   knows, so run `git add` on new ones.
3. **The host file wins.** A profile only sets defaults, which a device can change.

## Apply a change

Run these in the repository:

```bash
git add .
nix fmt
nix flake check
sudo nixos-rebuild switch --flake .
```

`nix flake check` finds mistakes before anything changes. `--flake .` picks the
device with the same name as the PC you're on. When it works, commit and push it.

## Examples

### Turn something on or off

```nix
# hosts/<device>/default.nix
profiles.workstation.enable = true; # the desktop and everyday apps ...
features.office.enable = false; # ... but without the office apps
features.gaming.enable = true; # and with games
```

### Add an app

Find its name at [search.nixos.org](https://search.nixos.org) and add it to the
group it fits:

```nix
# modules/nixos/features/media.nix
environment.systemPackages = with pkgs; [
  vlc # video player
  spotify
  gimp # new
];
```

Every device with `features.media` gets it. Some apps have an option, which also
sets up what they need. If there is one, use it instead of the package:

```nix
# modules/nixos/features/media.nix, next to environment.systemPackages
programs.obs-studio.enable = true;
```

### Add an app to one device only

```nix
# hosts/<device>/default.nix
{ pkgs, ... }: # replaces the first { of the file
{
  environment.systemPackages = [ pkgs.gimp ];
  # ... the rest of the file
}
```

### Add a feature

Create one file. Nothing else needs to import it:

```nix
# modules/nixos/features/notes.nix
# Note-taking apps.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.notes.enable = lib.mkEnableOption "note-taking apps";

  config = lib.mkIf config.features.notes.enable {
    environment.systemPackages = with pkgs; [
      obsidian
    ];
  };
}
```

Then switch it on in the host file with `features.notes.enable = true;`. If every
workstation should have it, add it to the profile instead:

```nix
# modules/nixos/profiles/workstation.nix, inside features = { ... }
notes.enable = lib.mkDefault true;
```

### Set up monitors

This is optional: monitors work by themselves. Listing their names gives each one
its own workspaces. `hyprctl monitors` shows the names.

```nix
# hosts/<device>/default.nix
desktop.hyprland.monitors = [
  "DP-1"
  "DP-2"
];
```

Only if the automatic settings are wrong, use a set instead of the name. `mode`,
`position` and `scale` are each optional:

```nix
# hosts/<device>/default.nix
desktop.hyprland.monitors = [
  {
    name = "DP-1";
    mode = "2560x1440@165";
    position = "0x0";
  }
  {
    name = "DP-2";
    position = "2560x0"; # to the right of DP-1
    scale = 1.25;
  }
];
```

### Change the look or the shortcuts

| What | Where |
|---|---|
| Colours, font, wallpaper | `modules/home/desktop/theme.nix` |
| Shortcuts, gaps, animations | `modules/home/desktop/hyprland.lua` |
| Bar | `modules/home/desktop/waybar.nix` and `waybar.css` |
| Terminal, launcher, notifications | `kitty.nix`, `fuzzel.nix`, `mako.nix` in the same folder |

For example, a shortcut that opens the browser with Super + B:

```lua
-- modules/home/desktop/hyprland.lua
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("brave"))
```

### Change personal settings

For yourself, on every device:

```nix
# users/<user>.nix
{
  programs.git = {
    enable = true;
    settings.user = {
      name = "Your Name";
      email = "you@example.com";
    };
  };
  programs.gh.enable = true; # GitHub, log in once with: gh auth login
}
```

### Use another keyboard layout, time zone or kernel

A German keyboard, Berlin time and the zen kernel are the defaults. One device
can differ:

```nix
# hosts/<device>/default.nix (the kernel needs { pkgs, ... }: at the top)
services.xserver.xkb.layout = "us";
# console.keyMap = "uk"; # only if the text console uses another name, as for "gb"
time.timeZone = "Europe/London";
boot.kernelPackages = pkgs.linuxPackages_latest;
```

## All switches

| Switch | What it does | In the workstation profile |
|---|---|---|
| `mainUser` | Name of your account (required) | |
| `profiles.workstation.enable` | Turns on everything marked ✓ | |
| `desktop.hyprland.enable` | Hyprland desktop with sound, bar, launcher and lock screen | ✓ |
| `desktop.hyprland.autoLogin` | Log in by itself and start locked | |
| `desktop.hyprland.monitors` | Workspaces and settings per monitor | |
| `features.browser.enable` | Brave with extensions | ✓ |
| `features.communication.enable` | Discord, TeamSpeak, Thunderbird | ✓ |
| `features.development.enable` | VS Code, Nix language server | ✓ |
| `features.media.enable` | VLC, Spotify | ✓ |
| `features.office.enable` | LibreOffice with spell checking | ✓ |
| `features.gaming.enable` | Steam, MangoHud | |
| `features.cybersecurity.enable` | Nmap, Wireshark, Burp Suite, ... | |
| `features.remoteDesktop.enable` | Sunshine (needs the desktop), RustDesk | |
| `features.vpn.enable` | Tailscale, WireGuard | |
| `features.autoUpdate.enable` | Follow the `main` branch by itself | |
| `device.disk` | Disk to install on, with the standard layout | |
| `device.cpu.amd.enable` | AMD processor | |
| `device.gpu.amd.enable` | AMD graphics card | |
| `device.bluetooth.enable` | Bluetooth | |
| `device.secureBoot.enable` | Signed boot loader, see [Turn on Secure Boot](#turn-on-secure-boot) | |
| `device.alwaysOn.enable` | Never sleep | |

## Add a device

Create a folder in `hosts/`. Its name becomes the name of the device. A complete
example for a laptop:

```nix
# hosts/laptop/default.nix
{
  imports = [ ./hardware-configuration.nix ];

  mainUser = "shdctx";
  profiles.workstation.enable = true;

  device = {
    disk = "/dev/disk/by-id/CHANGE-ME"; # installing ERASES this disk
    cpu.amd.enable = true;
    gpu.amd.enable = true;
    bluetooth.enable = true;
  };

  # The NixOS release at the first installation. An older one also works, but
  # never change it afterwards.
  system.stateVersion = "26.11";
}
```

Copy `hosts/shdctx/hardware-configuration.nix` next to it as a placeholder. The
real one is created during the installation.

- **Another user:** set `mainUser` and create `users/<name>.nix`. `{ }` is enough.
- **Intel or NVIDIA:** there are only modules for AMD so far. Add one to
  `modules/nixos/device/`, with `amd-cpu.nix` or `amd-gpu.nix` as a template.
- **Locking:** a device locks by itself before it sleeps, for example when you close
  the lid of a laptop.
- **Encryption:** the standard disk layout is not encrypted.
- **Another disk layout:** leave out `device.disk` and define the file systems in
  the host folder.

## Install a device

> [!WARNING]
> This erases the whole disk set in `device.disk`, including any other system on it,
> such as Windows. Back up first. Unplug every disk you don't need, especially one installed with this configuration before: both would have
> the same partition names.

Turn Secure Boot off in the firmware settings, because the installer doesn't start
with it. Then start the PC from the NixOS installer and connect it to the internet. Set the
installer to **your keyboard layout** first, for example with `sudo loadkeys de` in
the text installer or in the keyboard settings of the graphical one. Otherwise
your password may be saved with the wrong characters.

Replace `<device>` and `<user>` in the commands.

1. Get this repository:

   ```bash
   nix-shell -p git # only if the installer has no git
   git clone https://github.com/shdctx/nixos-config
   cd nixos-config
   ```

2. Find the disk by its size and model, then its full name:

   ```bash
   lsblk -o NAME,SIZE,MODEL
   ls -l /dev/disk/by-id/
   ```

   Set it as `device.disk` in `hosts/<device>/default.nix`, for example
   `/dev/disk/by-id/nvme-...`. Use the whole disk, not a name ending in `-part1`.

3. Detect the hardware:

   ```bash
   nixos-generate-config --no-filesystems --show-hardware-config > hosts/<device>/hardware-configuration.nix
   git add .
   ```

4. Erase, partition and mount the disk:

   ```bash
   sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- --mode destroy,format,mount --flake .#<device>
   ```

5. Install:

   ```bash
   sudo nixos-install --flake .#<device> \
     --option extra-substituters https://shdctx.cachix.org \
     --option extra-trusted-public-keys shdctx.cachix.org-1:oqWi9CrRIr02yPsn95hFAYFExame6zOoSOGwHZM+LNQ=
   ```

   The two options download what CI has already built instead of compiling it.

   At the end it asks for a root password. That one is for emergencies and is not
   the password of your own account.

6. Set your own password **before restarting**. Without it, you can't log in:

   ```bash
   sudo nixos-enter --root /mnt -c 'passwd <user>'
   ```

7. Keep the repository, including your changes, and restart:

   ```bash
   sudo cp -r . /mnt/home/<user>/nixos-config
   sudo nixos-enter --root /mnt -c 'chown -R <user>:users /home/<user>/nixos-config'
   reboot
   ```

Afterwards, in `~/nixos-config`, add your git name and GitHub login (see
[Change personal settings](#change-personal-settings)) and
[apply the change](#apply-a-change). Then run `gh auth login`, commit and push.
Automatic updates pause until you do.

With `features.remoteDesktop`, also open <https://localhost:47990> right away and set
Sunshine's login, because until then anyone on your network can claim it.

## Turn on Secure Boot

With `device.secureBoot`, the firmware only starts a boot loader signed with this
device's own key, and the boot loader refuses a changed menu or kernel. The key is
created during the installation and every update is signed by itself. Do this once,
after the installed system has started normally:

1. In the firmware settings, delete the Secure Boot keys. Depending on the
   mainboard, this is called "Clear Secure Boot keys" or "Reset to Setup Mode".
2. Start NixOS and add your key. `--microsoft` also keeps Microsoft's keys, which
   many graphics cards need to show a picture:

   ```bash
   sudo sbctl enroll-keys --microsoft
   ```

3. Turn Secure Boot on in the firmware settings and check it in NixOS:

   ```bash
   sudo sbctl status
   ```

`sbctl verify` lists the kernels as not signed. That's expected, because the boot
loader checks them itself. If the device doesn't start, turn Secure Boot off again:
everything also works without it.

The disk isn't encrypted, so Secure Boot doesn't stop someone who removes the disk
from reading or changing your files.

## Updates and undoing them

**Automatic:** with `features.autoUpdate`, a device pulls `main` into
`~/nixos-config` two minutes after every boot and builds it for the next boot. So
**merging to `main` installs a change**. It skips the update while the folder has
uncommitted changes, another branch checked out, or unpushed commits while `main`
has moved on. To see what it did:

```bash
journalctl -b -u nixos-config-pull -u nixos-config-update
```

**New package versions:** Renovate updates `flake.lock` on GitHub. By hand:

```bash
nix flake update
sudo nixos-rebuild switch --flake .
```

**Undo:** choose an older entry in the boot menu, or go back one version by
running this in the repository:

```bash
sudo nixos-rebuild switch --rollback --flake .
```

Then also revert the commit on `main`, or the next automatic update brings the
change back.
