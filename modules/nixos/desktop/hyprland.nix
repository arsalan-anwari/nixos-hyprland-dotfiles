{ pkgs, lib, ... }:

{
  programs.hyprland.enable = true;

  # Settings portal for GTK apps (dark mode, fonts, cursor) and file pickers.
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  # pam_systemd gives the desktop session CAP_WAKE_ALARM, user services don't
  # get it, and the kernel then won't let the portal open /proc/<app>/root to
  # identify the calling app: every request (file chooser, settings) fails
  # with "Portal operation not allowed". Give the portals the same capability.
  systemd.user.services = lib.genAttrs [ "xdg-desktop-portal" "xdg-document-portal" ] (_: {
    serviceConfig.AmbientCapabilities = [ "CAP_WAKE_ALARM" ];
  });

  environment.systemPackages = with pkgs; [
    # Shell around Hyprland (configs live in ./dotfiles)
    kitty                # terminal
    wofi                 # launcher, also used for the power menu
    waybar               # status bar
    mako                 # notifications
    libnotify            # notify-send
    swaybg               # wallpaper

    # Things the bar and keybinds call
    networkmanagerapplet # nm-applet tray icon + nm-connection-editor
    wiremix              # audio mixer TUI
    pasystray            # audio tray icon: devices, volume, mute
    pavucontrol          # per-app volume (pasystray's mixer)
    playerctl            # media keys
    brightnessctl        # laptop backlights
    ddcutil              # monitor brightness over DDC/CI (desktop screens)
    btop                 # resource monitor (click CPU / RAM)
    jq                   # JSON in bar scripts
    grim slurp           # screenshots
    eyedropper           # colour picker (Super+C)
    hyprpicker           # the Hyprland portal uses it to pick a pixel for eyedropper
    wl-clipboard         # wl-copy / wl-paste
  ];

  # DDC/CI: lets ddcutil talk to external monitors over I2C (brightness).
  hardware.i2c.enable = true;

  # Bluetooth, with blueman-applet in the bar's tray (started by hyprland.lua).
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
}
