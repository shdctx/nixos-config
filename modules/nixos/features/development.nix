# Programming tools and editors.
# Find package and option names at https://search.nixos.org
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
