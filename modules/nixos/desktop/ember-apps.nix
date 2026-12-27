{ pkgs, ... }:

let
  python = pkgs.python3.withPackages (p: [ p.pygobject3 ]);
  ember-apps = pkgs.stdenvNoCC.mkDerivation {
    name = "ember-apps";
    dontUnpack = true;
    dontWrapGApps = true;
    nativeBuildInputs = [ pkgs.wrapGAppsHook4 pkgs.gobject-introspection pkgs.makeWrapper ];
    buildInputs = [ pkgs.gtk4 ];
    installPhase = "true";
    # Runs the scripts from the live checkout so edits apply without a rebuild.
    postFixup = ''
      mkdir -p $out/bin
      makeWrapper ${python}/bin/python3 $out/bin/ember-shortcuts \
        "''${gappsWrapperArgs[@]}" \
        --add-flags '-I "$HOME/.config/ember/shortcuts/shortcuts.py"'
      makeWrapper ${python}/bin/python3 $out/bin/ember-player \
        "''${gappsWrapperArgs[@]}" \
        --add-flags '-I "$HOME/.config/ember/player/player.py"'
      makeWrapper ${pkgs.python3}/bin/python3 $out/bin/ember-settings \
        --prefix PATH : ${pkgs.imagemagick}/bin \
        --add-flags '-I "$HOME/.config/ember/settings/settings.py"'
    '';
  };

  # Rebuild from the config flake (/etc/nixos) with the live dotfiles checkout
  # as its `dotfiles` input, so local edits to the shared repo apply too.
  ember-rebuild = pkgs.writeShellApplication {
    name = "ember-rebuild";
    text = ''
      flake=$(realpath /etc/nixos)
      repo=$(realpath /etc/dotfiles/repo)
      host=''${1:-$(hostname)}
      exec nixos-rebuild switch --elevate sudo --flake "$flake#$host" \
        --override-input dotfiles "git+file://$repo"
    '';
  };
in
{
  environment.systemPackages = [ ember-apps ember-rebuild ];
}
