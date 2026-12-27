# Sound, for speakers, headphones and microphones.
{ config, lib, ... }:
{
  options.features.audio.enable = lib.mkEnableOption "audio";

  config = lib.mkIf config.features.audio.enable {
    # PipeWire handles all audio, including apps that expect PulseAudio or ALSA
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
    };
  };
}
