{ config, ... }:

let
  s = config.dotfiles.settings;
in
{
  time.timeZone = s.timeZone;
  i18n.defaultLocale = s.locale;
  services.xserver.xkb.layout = s.keyboardLayout;
  console.useXkbConfig = true;
}
