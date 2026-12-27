# The standard disk layout: a 1 GiB EFI partition and btrfs on the rest. disko
# partitions the disk with it during installation, and NixOS mounts it afterwards.
# A device with another layout leaves device.disk unset and brings its own.
{ config, lib, ... }:
{
  options.device.disk = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "/dev/disk/by-id/nvme-Samsung_SSD_990_PRO_2TB_S7KHNJ0W123456";
    description = "Disk to install on. Installing ERASES it, including any other system on it.";
  };

  config = lib.mkIf (config.device.disk != null) {
    disko.devices.disk.main = {
      type = "disk";
      device = config.device.disk;
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };

          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [
                "-f"
                "-L"
                "nixos"
              ];
              subvolumes = {
                "@root" = {
                  mountpoint = "/";
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
                "@home" = {
                  mountpoint = "/home";
                  mountOptions = [
                    "compress=zstd"
                  ];
                };
                "@nix" = {
                  mountpoint = "/nix";
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
              };
            };
          };
        };
      };
    };

    # Check the file system for errors once a month
    services.btrfs.autoScrub.enable = true;
  };
}
