# Ember cursor theme: flat, square-cornered cursors with a hairline outline
# in the Ember accent, rendered from ./svg into an Xcursor theme.
# Edit the SVGs / cursors.list, or override the colours:
#   ember-cursors.override { line = "#8f6f6e"; }
{
  lib,
  stdenvNoCC,
  librsvg,
  xcursorgen,
  fill ? "#0a0a0a", # body      (ember base)
  line ? "#d2b5ab", # outline   (ember accent)
  acc2 ? "#8f6f6e", # spinner tail (ember rose)
  sizes ? [ 24 32 48 64 96 ],
}:

stdenvNoCC.mkDerivation {
  pname = "ember-cursors";
  version = "1.0";
  src = lib.cleanSource ./.;

  nativeBuildInputs = [ librsvg xcursorgen ];

  dontConfigure = true;
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    bash ./build.sh $out/share/icons/Ember "${fill}" "${line}" "${acc2}" "${lib.concatMapStringsSep " " toString sizes}"
    runHook postInstall
  '';

  meta = {
    description = "Ember cursor theme";
    platforms = lib.platforms.linux;
  };
}
