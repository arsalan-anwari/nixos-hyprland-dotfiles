# Ember boot splash (Plymouth "script" theme).
# The splash is the desktop wallpaper itself, so the hand-off into Hyprland
# (which draws the same wallpaper) is seamless. A thin accent line sweeps
# in the middle of the screen while the system boots and is hidden before Plymouth
# quits, so the last frame matches the desktop exactly.
{ stdenvNoCC, imagemagick, wallpaper, accent ? "d2b5ab", logo ? null }:

stdenvNoCC.mkDerivation {
  pname = "ember-plymouth";
  version = "1.0";

  src = ./.;
  nativeBuildInputs = [ imagemagick ];

  installPhase = ''
    runHook preInstall
    dir=$out/share/plymouth/themes/ember
    mkdir -p $dir

    # Same picture as the desktop: ember-settings draws the logo the same way.
    ${if logo == null then "cp ${wallpaper} $dir/wallpaper.png" else ''
      sed 's/#ACCENT/#${accent}/g' ${logo} > logo.svg
      magick ${wallpaper} \( -background none logo.svg \) -gravity center -composite $dir/wallpaper.png
    ''}
    cp ember.script $dir/ember.script

    # 1x1 pixels, stretched by the script into the track and the sweep.
    magick -size 1x1 xc:'#2a2524' $dir/track.png
    magick -size 1x1 xc:'#${accent}' $dir/sweep.png

    cat > $dir/ember.plymouth <<PLY
    [Plymouth Theme]
    Name=Ember
    Description=Ember boot splash
    ModuleName=script

    [script]
    ImageDir=$dir
    ScriptFile=$dir/ember.script
    PLY
    runHook postInstall
  '';
}
