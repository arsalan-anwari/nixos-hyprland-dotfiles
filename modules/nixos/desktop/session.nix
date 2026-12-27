# Boot straight into Hyprland as the user from settings, with no login manager.
#
# This replaces greetd: greetd switches tty1 to text mode and clears it before
# starting the session, which shows up as a black screen between the boot
# splash and the desktop. This service leaves the screen alone, so the splash
# stays visible until Hyprland draws the (identical) wallpaper over it.
#
# There is no logout: if Hyprland exits or crashes it is started again.
# For a text console, press Ctrl+Alt+F2.
{ pkgs, config, lib, ... }:

let
  user = config.dotfiles.settings.user;
  plymouth = "${config.boot.plymouth.package}/bin/plymouth";
in
{
  systemd.services.hyprland-session = {
    description = "Hyprland session for ${user}";
    # Lets the plymouth shutdown/reboot units order themselves after it.
    aliases = [ "display-manager.service" ];

    after = [
      "systemd-user-sessions.service"
      "systemd-logind.service"
      "plymouth-handoff.service"
      "getty@tty1.service"
    ];
    wants = [ "dbus.socket" "systemd-logind.service" "plymouth-handoff.service" ];
    conflicts = [ "getty@tty1.service" ];
    wantedBy = [ "graphical.target" ];
    # Never kill the running desktop on nixos-rebuild switch.
    restartIfChanged = false;
    unitConfig.ConditionPathExists = "/dev/tty1";

    environment = {
      XDG_SESSION_TYPE = "wayland";
      XDG_SESSION_DESKTOP = "Hyprland";
      XDG_CURRENT_DESKTOP = "Hyprland";
    };

    serviceConfig = {
      User = user;
      PAMName = "hyprland-session";
      WorkingDirectory = "~";
      # Login shell, so /etc/profile (PATH, session variables) is applied.
      # pam_systemd hands the session an ambient CAP_WAKE_ALARM; apps would inherit it,
      # and bubblewrap (buildFHSEnv apps such as OnlyOffice) refuses to start with it.
      ExecStart = "${pkgs.bashInteractive}/bin/bash -l -c 'ember-settings --sync; exec ${pkgs.util-linux}/bin/setpriv --inh-caps=-all --ambient-caps=-all start-hyprland'";
      Restart = "always";
      RestartSec = 1;

      # A VT is needed for the logind seat, but don't reset or clear it
      # (that's what caused the black screen with greetd).
      TTYPath = "/dev/tty1";
      StandardInput = "tty-fail";
      # Keep Hyprland's log off the console, so nothing shows up on tty1
      # when the session ends at shutdown.
      StandardOutput = "journal";
      StandardError = "journal";
      UtmpIdentifier = "tty1";
      UtmpMode = "user";
      IgnoreSIGPIPE = false;
    };
  };

  security.pam.services.hyprland-session.startSession = true;

  # Don't put a login prompt on tty1.
  systemd.services."autovt@tty1".enable = false;
  systemd.defaultUnit = "graphical.target";

  # Hand the screen over from the boot splash: Plymouth quits but leaves its
  # last frame (the wallpaper) on screen, instead of plymouth-quit.service
  # switching to a text console first.
  systemd.services.plymouth-handoff = lib.mkIf config.boot.plymouth.enable {
    description = "Quit Plymouth, keeping the splash on screen";
    after = [ "plymouth-start.service" "systemd-user-sessions.service" ];
    conflicts = [ "plymouth-quit.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "-${plymouth} quit --retain-splash";
    };
  };
  systemd.services.hyprland-session.onFailure =
    lib.mkIf config.boot.plymouth.enable [ "plymouth-quit.service" ];
  # Otherwise multi-user.target would start plymouth-quit (text console)
  # and, through the conflict, cancel the hand-off.
  systemd.services.plymouth-quit = lib.mkIf config.boot.plymouth.enable {
    wantedBy = lib.mkForce [ ];
  };
}
