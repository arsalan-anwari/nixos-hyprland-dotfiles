# Settings and dotfile links.
#
# `dotfiles.settingsFile` is the settings.json of your config flake (written by
# the settings menu, Super+M); it is merged over ../../../settings.default.json
# and read by every module as `config.dotfiles.settings`.
#
# Folders from ./dotfiles are symlinked into the user's home. The links point
# at the live checkout (settings.paths.dotfiles), not the Nix store, so editing
# a file takes effect right away; a rebuild is only needed when you add or
# remove an entry in `dotfiles.links`.
{ config, lib, ... }:

let
  cfg = config.dotfiles;
  s = cfg.settings;
  home = config.users.users.${s.user}.home;
  source = src: if lib.hasPrefix "/" src then src else "${s.paths.dotfiles}/dotfiles/${src}";
in
{
  options.dotfiles = {
    settingsFile = lib.mkOption {
      type = lib.types.path;
      description = "settings.json of the config flake.";
    };
    settings = lib.mkOption {
      type = lib.types.attrs;
      readOnly = true;
      description = "settings.default.json merged with settingsFile.";
    };
    links = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      example = { ".config/hypr" = "hypr"; ".config/foo" = "/home/me/nixos-config/foo"; };
      description = "Map of path in $HOME -> path under <dotfiles>/dotfiles, or an absolute path.";
    };
  };

  config = {
    dotfiles.settings = lib.recursiveUpdate
      (lib.importJSON ../../../settings.default.json)
      (lib.importJSON cfg.settingsFile);

    dotfiles.links = {
      ".config/hypr" = "hypr";
      ".config/git" = "git";
      ".config/ember" = "ember"; # shared palette, wallpapers, settings menu
      ".config/waybar" = "waybar";
      ".config/wofi" = "wofi";
      ".config/mako" = "mako";
      ".config/kitty" = "kitty";
      ".config/gtk-3.0" = "gtk-3.0";
      ".config/gtk-4.0" = "gtk-4.0";
      ".config/qt5ct" = "qt5ct";
      ".config/qt6ct" = "qt6ct";
      # KDE apps (Dolphin) take their colours from a named scheme, else Breeze Light.
      ".config/kdeglobals" = "kde/kdeglobals";
      ".local/share/color-schemes/Ember.colors" = "kde/Ember.colors";
      ".config/zed" = "zed";
      ".config/zsh" = "zsh";
      ".config/nvim" = "nvim";
      ".config/wiremix" = "wiremix";
    } // lib.optionalAttrs s.features.music {
      ".config/mpd" = "mpd";
      ".config/rmpc" = "rmpc";
    } // lib.optionalAttrs s.features.office {
      ".local/share/onlyoffice/desktopeditors/uithemes" = "ember/onlyoffice";
    } // lib.optionalAttrs s.features.development {
      ".config/@nimbalyst/electron/extensions/ember" = "nimbalyst/ember";
    } // lib.optionalAttrs s.features.gfx {
      ".config/goxel/themes" = "goxel/themes";
    } // lib.optionalAttrs s.features.claude {
      # settings.local.json, credentials and CLAUDE.md stay local
      # (or come from your config flake as absolute links).
      ".claude/settings.json" = lib.mkDefault "claude/settings.json";
      ".claude/themes" = "claude/themes";
      ".claude/hooks" = "claude/hooks";
    };

    systemd.tmpfiles.rules = lib.mapAttrsToList
      (target: src: "L+ ${home}/${target} - - - - ${source src}")
      cfg.links
      # Parents tmpfiles would otherwise create as root, in folders these apps write to.
      ++ map (d: "d ${home}/${d} - ${s.user} users -")
        (lib.optionals s.features.development [ ".config/@nimbalyst" ".config/@nimbalyst/electron" ".config/@nimbalyst/electron/extensions" ]
          ++ lib.optional s.features.gfx ".config/goxel")
      ++ [
        # nixos-rebuild reads the flake from /etc/nixos.
        "L+ /etc/nixos - - - - ${s.paths.flake}"
        # Fixed paths for configs that can't use ~ or relative paths
        # (wofi CSS, qt5ct, Claude Code's plugin marketplace).
        "d /etc/dotfiles 0755 root root -"
        "L+ /etc/dotfiles/repo - - - - ${s.paths.dotfiles}"
        "L+ /etc/dotfiles/state - - - - ${home}/.local/state/dotfiles"
      ];
  };
}
