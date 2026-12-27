# Programming tools and editors.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.development.enable = lib.mkEnableOption "development tools";

  config = lib.mkIf config.features.development.enable {
    environment.systemPackages = with pkgs; [
      vscode
      nixd # Nix language server, for editing this config
    ];
  };
}
