# Files: Dolphin (file manager, Super+L), and with features.nextcloud the
# Nextcloud desktop client. Nextcloud is started by Hyprland (hyprland.lua) and
# its folders are picked in its own settings window.
{ config, lib, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    kdePackages.dolphin
    exfatprogs
    # Adds Compress/Extract to Dolphin's right-click menu.
    kdePackages.ark
  ] ++ lib.optional config.dotfiles.settings.features.nextcloud nextcloud-client;

  # Folders opened from other apps ("Show in folder", xdg-open) go to Dolphin.
  xdg.mime.defaultApplications."inode/directory" = "org.kde.dolphin.desktop";

  # Nextcloud keeps its login in a Secret Service keyring. There's no login
  # password to unlock it with (autologin), so the keyring has an empty password.
  services.gnome.gnome-keyring.enable = true;

  # Lets Dolphin list and mount external drives.
  services.udisks2.enable = true;
}
