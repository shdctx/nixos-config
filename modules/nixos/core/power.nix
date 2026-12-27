# The PC never sleeps, so it's always reachable, for example with Moonlight.
# Nothing turns the screen off or locks it after a while either: that would
# need an idle program such as hypridle, which isn't installed.
{
  # Turns sleep off for everything: menus, apps and the sleep key
  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowSuspendThenHibernate = false;
    AllowHybridSleep = false;
  };
}
