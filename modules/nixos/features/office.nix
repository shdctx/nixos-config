# Office suite, documents and notes.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.office.enable = lib.mkEnableOption "office apps";

  config = lib.mkIf config.features.office.enable {
    environment.systemPackages = with pkgs; [
      libreoffice
      # Spell checking in LibreOffice
      hunspell
      hunspellDicts.de_DE
      hunspellDicts.en_US
    ];
  };
}
