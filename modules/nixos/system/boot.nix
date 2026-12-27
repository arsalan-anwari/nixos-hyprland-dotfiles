{ config, pkgs, ... }:

let
  look = config.dotfiles.settings.look;
  accents = builtins.fromJSON (builtins.readFile ../../../dotfiles/ember/accents.json);
in
{
  # EFI boot loader. The menu is hidden: hold Space (or press it repeatedly)
  # while the PC starts to pick an older generation.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 0;

  # Ember splash screen instead of kernel/systemd text (pkgs/ember-plymouth),
  # showing the wallpaper and accent picked in the settings menu.
  # Press Esc during boot to see the log.
  boot.plymouth = {
    enable = true;
    theme = "ember";
    themePackages = [
      (pkgs.callPackage ../../../pkgs/ember-plymouth {
        wallpaper = ../../../dotfiles/ember/wallpapers + "/${look.wallpaper}.png";
        accent = builtins.head (accents.${look.accent} or accents.rose);
        logo = if look.logo then ../../../dotfiles/ember/logo.svg else null;
      })
    ];
    # Draw on the firmware framebuffer right away instead of waiting for the
    # GPU driver; Plymouth moves over to it once it's loaded. For the splash
    # at the native mode from the start, add your GPU driver to
    # boot.initrd.kernelModules (e.g. "amdgpu") in your config flake.
    extraConfig = "UseSimpledrm=1";
  };

  # Keep the console silent so nothing is drawn over the splash.
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet"
    "splash"
    "rd.udev.log_level=3"
    "udev.log_priority=3"
    "rd.systemd.show_status=auto"
    "systemd.show_status=auto"
    "vt.global_cursor_default=0"
  ];
}
