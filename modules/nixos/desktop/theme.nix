# Ember theme: fonts, cursor, icons and the GTK/Qt plumbing.
# The actual colours live in ./dotfiles (see dotfiles/theme/README.md).
{ pkgs, ... }:

let
  # Square, flat cursors with an accent outline (pkgs/ember-cursors).
  ember-cursors = pkgs.callPackage ../../../pkgs/ember-cursors { };
in
{
  fonts = {
    packages = with pkgs; [
      inter                    # UI text in GTK/Qt apps
      nerd-fonts.jetbrains-mono # bar, launcher, terminal, editor (+ icons)
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts = {
      sansSerif = [ "Inter" "Noto Sans" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  environment.systemPackages = with pkgs; [
    adw-gtk3            # GTK3 port of libadwaita, recoloured by dotfiles/gtk-3.0
    papirus-icon-theme
    ember-cursors
  ];

  # Qt apps read their style and colours from qt5ct / qt6ct
  # (dotfiles/qt5ct, dotfiles/qt6ct).
  qt = {
    enable = true;
    platformTheme = "qt5ct";
  };

  # GTK4 / libadwaita and the settings portal read these from dconf.
  programs.dconf = {
    enable = true;
    profiles.user.databases = [{
      settings."org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        gtk-theme = "adw-gtk3-dark";
        icon-theme = "Papirus-Dark";
        cursor-theme = "Ember";
        cursor-size = pkgs.lib.gvariant.mkInt32 24;
        font-name = "Inter 10";
        document-font-name = "Inter 10";
        monospace-font-name = "JetBrainsMono Nerd Font 10";
      };
    }];
  };

  environment.sessionVariables = {
    XCURSOR_THEME = "Ember";
    XCURSOR_SIZE = "24";
  };
}
