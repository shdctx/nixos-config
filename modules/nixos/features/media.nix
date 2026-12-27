# Players and editors for music, video and images.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.media.enable = lib.mkEnableOption "media apps";

  config = lib.mkIf config.features.media.enable {
    environment.systemPackages = with pkgs; [
      vlc # video player
      spotify
    ];

    # Browser extensions (installed in Brave, see browser.nix)
    programs.chromium.extensions = [
      "fphegifdehlodcepfkgofelcenelpedj" # 7TV Nightly
    ];
  };
}
