#!/usr/bin/env bash
# Generates wallpapers/<style>.png in the Ember palette (neutral colours, so
# they suit any accent). The tick marks frame the spot where the boot splash
# draws its loading line (pkgs/ember-plymouth/ember.script).
#   nix shell nixpkgs#imagemagick -c ./make-wallpaper.sh [grid|dots|lines|void|all] [WxH]
set -euo pipefail
cd "$(dirname "$0")"

style=${1:-all}
size=${2:-1920x1080}
W=${size%x*}; H=${size#*x}
font=$(fc-match -f '%{file}' 'JetBrainsMono Nerd Font:style=Regular')
cx=$((W / 2)); cy=$((H / 2))
x0=$((cx - 120)); y0=$((cy - 138)); x1=$((cx + 120)); y1=$((cy + 138))

marks=()
mark() {
  local x=$1 y=$2 dx=$3 dy=$4
  marks+=(-draw "line $x,$y $((x + dx)),$y" -draw "line $x,$y $x,$((y + dy))")
}
mark $x0 $y0 12 12; mark $x1 $y0 -12 12; mark $x0 $y1 12 -12; mark $x1 $y1 -12 -12

pattern() {
  local d=()
  case $1 in
    grid)
      for ((x = 0; x <= W; x += 24)); do d+=(-stroke '#0b0a0a' -draw "line $x,0 $x,$H"); done
      for ((y = 0; y <= H; y += 24)); do d+=(-stroke '#0b0a0a' -draw "line 0,$y $W,$y"); done
      for ((x = cx % 120; x <= W; x += 120)); do d+=(-stroke '#161313' -draw "line $x,0 $x,$H"); done
      for ((y = cy % 120; y <= H; y += 120)); do d+=(-stroke '#161313' -draw "line 0,$y $W,$y"); done ;;
    dots)
      d+=(-fill '#1c1817' -stroke none)
      for ((y = cy % 24; y <= H; y += 24)); do
        for ((x = cx % 24; x <= W; x += 24)); do d+=(-draw "point $x,$y"); done
      done ;;
    lines)
      d+=(-stroke '#0f0d0c')
      for ((x = -H; x <= W; x += 18)); do d+=(-draw "line $x,$H $((x + H)),0"); done ;;
    void) ;;
  esac
  ((${#d[@]} == 0)) || printf '%s\0' "${d[@]}"
}

make() {
  local args=()
  mapfile -d '' args < <(pattern "$1")
  magick -size "${W}x${H}" xc:'#000000' -strokewidth 1 "${args[@]}" \
    -stroke '#3a3433' "${marks[@]}" \
    -stroke none -font "$font" -pointsize 11 -fill '#3a3433' \
    -annotate +24+$((H - 24)) "NIXOS // HYPRLAND // ${1^^}" \
    "wallpapers/$1.png"
  echo "wrote wallpapers/$1.png (${W}x${H})"
}

mkdir -p wallpapers
if [[ $style == all ]]; then for s in grid dots lines void; do make "$s"; done; else make "$style"; fi
