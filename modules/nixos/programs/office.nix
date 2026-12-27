# features.office: OnlyOffice, themed in Ember: the theme is dotfiles/ember/onlyoffice/theme-ember.json,
# linked into ~/.local/share/onlyoffice/desktopeditors/uithemes.
#
# Custom dark themes don't work in the 10.0 editors as shipped: their colours
# are written with the same specificity as app.css's .theme-type-dark rule,
# which loads later and wins, and they're only written when the theme is picked
# again inside an editor. The patch raises the specificity and writes them at
# load. --replace-fail makes an update that changes this code fail the build.
{ config, lib, pkgs, ... }:

let
  onlyoffice = pkgs.onlyoffice-desktopeditors.override {
    buildFHSEnv = args:
      let
        orig = args.passthru.derivation;
        patched = orig.overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            web=$out/share/desktopeditors/editors/web-apps/apps
            substituteInPlace $web/common/main/lib/controller/Themes.js \
              --replace-fail "[':root .', id, '{']" "[':root body.', id, '{']" \
              --replace-fail "// write_theme_css(item.id," "write_theme_css(item.id,"
            pages=$(grep -rlF 'inject_style_tag("."+objtheme.id' $web)
            test -n "$pages"
            for f in $pages; do
              substituteInPlace $f --replace-fail \
                'inject_style_tag("."+objtheme.id' 'inject_style_tag(":root body."+objtheme.id'
            done
          '';
        });
      in
      pkgs.buildFHSEnv (args // {
        targetPkgs = p: map (d: if d == orig then patched else d) (args.targetPkgs p);
      });
  };
in
lib.mkIf config.dotfiles.settings.features.office {
  environment.systemPackages = [ onlyoffice ];
}
