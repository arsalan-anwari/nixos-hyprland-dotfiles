{ config, ... }:

{
  networking.hostName = config.dotfiles.settings.hostname;
  networking.networkmanager.enable = true;
}
