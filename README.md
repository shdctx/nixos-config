# nixos-config

NixOS and Home Manager configuration for my devices. Shared modules describe
what is possible, and each device has one short file that says what it uses.

## Layout

| Path | Contents |
|---|---|
| `hosts/<device>/` | One folder per device: its switches, disk layout and hardware |
| `users/<user>.nix` | Personal Home Manager settings, the same on every device |
| `modules/nixos/core/` | Basics for every device: boot, network, language, user |
| `modules/nixos/device/` | `device.*`: hardware, and never sleeping |
| `modules/nixos/desktop/` | `desktop.*`: the Hyprland desktop, system side |
| `modules/nixos/features/` | `features.*`: app groups, audio, automatic updates |
| `modules/nixos/profiles/` | `profiles.*`: ready-made sets of the above |
| `modules/home/` | Per-user side of the desktop: theme, bar, terminal, ... |
| `lib/`, `checks.nix` | Helpers for `flake.nix`, and what `nix flake check` runs |

Every `.nix` file below `modules/nixos` and `modules/home` is loaded
automatically, and every folder in `hosts/` is a device. Nix only sees files git
knows about, so run `git add` on new files first.

## Common changes

- **Add an app:** add the package to the matching file in `modules/nixos/features/`.
- **Add a feature:** copy a file in `modules/nixos/features/`, rename its option,
  and switch it on in `hosts/<device>/default.nix`.
- **Turn off part of a profile:** for example `features.office.enable = false;`
  in the host file. Host files win over profiles.
- **Change the look:** colours, font and wallpaper are in
  `modules/home/desktop/theme.nix`, keybindings in `hyprland.lua` next to it.

Then check and apply it:

```bash
nix fmt
nix flake check
sudo nixos-rebuild switch --flake .
```

## Add a device

1. Copy `hosts/shdctx` to `hosts/<device>`. The folder name becomes the host name.
2. In its `default.nix`, choose the profile, features and hardware. Set
   `system.stateVersion` to the release you install, then never change it.
3. Only AMD hardware has modules so far. For an Intel CPU or an NVIDIA GPU, add a
   file to `modules/nixos/device/`.

## Install a device

> [!WARNING]
> This erases the whole disk set in `hosts/<device>/disko.nix`.

Boot the NixOS installer, clone this repository and run these inside it:

1. Find the disk with `ls -l /dev/disk/by-id/` and set it in `disko.nix`.
2. Partition and mount it:

   ```bash
   sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- --mode destroy,format,mount hosts/<device>/disko.nix
   ```

3. Replace the hardware file with the real one:

   ```bash
   nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > hosts/<device>/hardware-configuration.nix
   ```

4. Run `git add .`, then install:

   ```bash
   sudo nixos-install --flake .#<device>
   ```

5. Set the password **before** restarting, or you can't get past the lock screen:

   ```bash
   sudo nixos-enter --root /mnt -c 'passwd <user>'
   ```

6. Commit and push the changed host files.

## Automatic updates

With `features.autoUpdate.enable`, a device pulls `main` into `~/nixos-config`
after every boot and builds it for the next one. Merging to `main` therefore
installs a change. This needs a clone at that path, and it skips the update if
the clone has uncommitted changes or is on another branch.
