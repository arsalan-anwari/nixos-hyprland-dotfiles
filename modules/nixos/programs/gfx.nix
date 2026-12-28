# features.gfx: Blender and Goxel, themed in Ember.
#
# Blender runs dotfiles/blender/startup/ember_theme.py from the extra script
# path on every start. Goxel lists dotfiles/goxel/themes; the patch makes it
# pick user themes as the default too, and makes "ember" the default, so an
# explicit choice in its settings still wins.
{ config, lib, pkgs, ... }:

let
  s = config.dotfiles.settings;
  goxel = pkgs.goxel.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/goxel.h --replace-fail '"dark"' '"ember"'
      substituteInPlace src/theme.c --replace-fail 'free(data);' \
        'if (strcmp(theme->name, GOXEL_DEFAULT_THEME) == 0) g_theme = *theme; free(data);'
    '';
  });
in
lib.mkIf s.features.gfx {
  environment.systemPackages = [ pkgs.blender goxel ];

  environment.sessionVariables.BLENDER_SYSTEM_SCRIPTS = "${s.paths.dotfiles}/dotfiles/blender";
}
