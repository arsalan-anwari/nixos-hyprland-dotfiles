# Nimbalyst: AI workspace for Claude Code sessions, docs and trackers
# (https://github.com/nimbalyst/nimbalyst), from its AppImage.
{ appimageTools, fetchurl }:

let
  pname = "nimbalyst";
  version = "0.87.2";
  src = fetchurl {
    url = "https://github.com/nimbalyst/nimbalyst/releases/download/v${version}/Nimbalyst-Linux.AppImage";
    hash = "sha256-lOTdazaFCj8pFZJeiVyG+UMaBKqGFFw4X42WDxgoQWA=";
  };
  contents = appimageTools.extractType2 { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;
  extraInstallCommands = ''
    install -Dm444 ${contents}/nimbalyst.desktop $out/share/applications/nimbalyst.desktop
    substituteInPlace $out/share/applications/nimbalyst.desktop \
      --replace-fail 'Exec=AppRun --no-sandbox' 'Exec=nimbalyst --ozone-platform-hint=auto'
    cp -r ${contents}/usr/share/icons $out/share
  '';
}
