# features.mozilla: Firefox and Thunderbird, themed in Ember.
# The theme is plain userChrome/userContent CSS in dotfiles/ember/mozilla.
# Profiles get random folder names, so a small user service links each
# profile's `chrome` folder to the repo whenever a profiles.ini appears or
# changes.
{ config, lib, pkgs, ... }:

let
  prefs = {
    # Load userChrome.css / userContent.css from the profile.
    "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
    # Dark UI and dark web content.
    "ui.systemUsesDarkTheme" = 1;
    "layout.css.prefers-color-scheme.content-override" = 0;
    # Square corners on the window itself.
    "widget.gtk.rounded-bottom-corners.enabled" = false;
    # Let SVG icons pick up our colours.
    "svg.context-properties.content.enabled" = true;
  };
in
lib.mkIf config.dotfiles.settings.features.mozilla {
  programs.firefox = {
    enable = true;
    preferences = prefs // {
      # Hyprland has no title bars: keep tabs in their own strip, no window buttons.
      "browser.tabs.inTitlebar" = 0;
      "browser.compactmode.show" = true;
      "browser.newtabpage.activity-stream.newtabWallpapers.enabled" = false;
    };
  };

  xdg.mime.defaultApplications."application/pdf" = "firefox.desktop";

  # Thunderbird doesn't read /etc/thunderbird policies, so its prefs live in
  # dotfiles/ember/mozilla/thunderbird/user.js (linked into each profile).
  programs.thunderbird.enable = true;

  # `ember-mozilla-check`: after updating, lists any variable/ID/class the theme
  # uses that the installed Firefox/Thunderbird no longer has.
  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "ember-mozilla-check";
      runtimeInputs = [ pkgs.unzip pkgs.python3 ];
      text = ''exec python3 -I ${../../../dotfiles/ember/mozilla/check-theme.py} "$@"'';
    })
  ];

  # Link <profile>/chrome -> ~/.config/ember/mozilla/<app>/chrome for every profile.
  systemd.user.services.ember-mozilla-theme = {
    description = "Link the Ember theme into Firefox/Thunderbird profiles";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.bash}/bin/bash %h/.config/ember/mozilla/link-profiles";
    };
    wantedBy = [ "default.target" ];
  };
  systemd.user.paths.ember-mozilla-theme = {
    description = "Watch for new Firefox/Thunderbird profiles";
    pathConfig.PathChanged = [
      "%h/.config/mozilla/firefox/profiles.ini"
      "%h/.mozilla/firefox/profiles.ini"
      "%h/.thunderbird/profiles.ini"
      "%h/.config/thunderbird/profiles.ini"
      "%h/.config/mozilla/thunderbird/profiles.ini"
    ];
    wantedBy = [ "default.target" ];
  };
}
