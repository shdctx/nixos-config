# Chat, voice and e-mail apps.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.features.communication.enable = lib.mkEnableOption "communication apps";

  config = lib.mkIf config.features.communication.enable {
    environment.systemPackages = with pkgs; [
      (discord.override { withVencord = true; })
      teamspeak6-client # teamspeak
      thunderbird # e-mail
    ];
  };
}
