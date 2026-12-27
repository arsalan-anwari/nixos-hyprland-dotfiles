#!/usr/bin/env bash
# Render the Ember cursor theme.
#   build.sh <out-dir> <fill> <line> <acc2> "<sizes>"
# Needs rsvg-convert and xcursorgen on PATH.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
out=$1 fill=$2 line=$3 acc2=$4 sizes=$5
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
mkdir -p "$out/cursors"

hdr='<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">'
arrow=$(sed -n 's/^ *\(<path .*\)$/\1/p' "$src/svg/default.svg")
cell() { # x y size colour
  echo "<rect x=\"$1\" y=\"$2\" width=\"$3\" height=\"$3\" fill=\"$4\" stroke=\"@LINE@\" stroke-width=\"1\"/>"
}

# wait: 3x3 ring of square cells, one lit cell walking clockwise with a dim tail.
ring=("5 5" "10 5" "15 5" "15 10" "15 15" "10 15" "5 15" "5 10")
for f in 0 1 2 3 4 5 6 7; do
  { echo "$hdr"
    for i in 0 1 2 3 4 5 6 7; do
      c=@FILL@
      (( i == f )) && c=@LINE@
      (( i == (f + 7) % 8 )) && c=@ACC2@
      cell ${ring[i]} 4 "$c"
    done
    echo '</svg>'; } > "$work/wait-0$f.svg"
done

# progress: the arrow plus a 2x2 cell badge, lit cell walking clockwise.
quad=("14.5 14.5" "19 14.5" "19 19" "14.5 19")
for f in 0 1 2 3; do
  { echo "$hdr"; echo "$arrow"
    for i in 0 1 2 3; do
      c=@FILL@; (( i == f )) && c=@LINE@
      cell ${quad[i]} 3.5 "$c"
    done
    echo '</svg>'; } > "$work/progress-0$f.svg"
done
cp "$src"/svg/*.svg "$work/"

# Colours.
sed -i -e "s/@FILL@/$fill/g" -e "s/@LINE@/$line/g" -e "s/@ACC2@/$acc2/g" "$work"/*.svg

grep -v '^\s*\(#\|$\)' "$src/cursors.list" | while read -r name hx hy delay aliases; do
  if [[ $delay == - ]]; then frames=("$work/$name.svg"); else frames=("$work/$name"-*.svg); fi
  : > "$work/$name.cfg"
  for s in $sizes; do
    x=$(awk -v h="$hx" -v s="$s" 'BEGIN{printf "%d", h*s/24 + 0.5}')
    y=$(awk -v h="$hy" -v s="$s" 'BEGIN{printf "%d", h*s/24 + 0.5}')
    for fr in "${frames[@]}"; do
      png="${fr%.svg}-$s.png"
      rsvg-convert -w "$s" -h "$s" "$fr" -o "$png"
      echo "$s $x $y $png ${delay/-/}" >> "$work/$name.cfg"
    done
  done
  xcursorgen "$work/$name.cfg" "$out/cursors/$name"
  for a in $aliases; do ln -sf "$name" "$out/cursors/$a"; done
done

cat > "$out/index.theme" <<THEME
[Icon Theme]
Name=Ember
Comment=Flat square cursors in the Ember palette
THEME
cp "$out/index.theme" "$out/cursor.theme"
