# features.logitech: Logitech receivers. udev rules give the desktop user
# hidraw access so Solaar can read device batteries (custom/logitech in waybar).
{ config, lib, pkgs, ... }:

lib.mkIf config.dotfiles.settings.features.logitech {
  hardware.logitech.wireless.enable = true;
  environment.systemPackages = [ pkgs.solaar ];
}
