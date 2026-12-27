# For devices that must always be reachable, for example with Moonlight: turns
# sleep off for everything, including menus, apps and the sleep key.
#
# Nothing turns the screen off or locks it after a while either. That would
# need an idle program such as hypridle, which isn't installed.
{ config, lib, ... }:
{
  options.device.alwaysOn.enable = lib.mkEnableOption "never letting the device sleep";

  config = lib.mkIf config.device.alwaysOn.enable {
    systemd.sleep.settings.Sleep = {
      AllowSuspend = false;
      AllowHibernation = false;
      AllowSuspendThenHibernate = false;
      AllowHybridSleep = false;
    };
  };
}
