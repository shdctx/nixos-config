# Web browsers.
# Find package and option names at https://search.nixos.org
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.browser.enable = lib.mkEnableOption "web browsers";

  config = lib.mkIf config.features.browser.enable {
    environment.systemPackages = with pkgs; [
      brave
    ];

    programs.chromium = {
      enable = true;
      extensions = [
        "eimadpbcbfnmbkopoojfekhnkhdbieeh" # Dark Reader
        "ddkjiahejlhfcafbddmgiahcphecmpfh" # uBlock Origin Lite
        "gebbhagfogifgggkldgodflihgfeippi" # Return YouTube Dislike
        "ghmbeldphafepmbegfdlkpapadhbakde" # Proton Pass
      ];
    };
  };
}
