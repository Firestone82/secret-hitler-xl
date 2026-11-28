#!/usr/bin/env bash
# Exports every printable part to models/stl/ (binary STL). Needs OpenSCAD 2021.01 or newer.
#   bash models/export.sh
set -euo pipefail
cd "$(dirname "$0")"
OUT=stl
rm -f "$OUT"/*.stl
mkdir -p "$OUT"

scad() { # out.stl file.scad -D ...
  local out="$1" file="$2"; shift 2
  openscad --export-format binstl -o "$OUT/$out" "$@" "$file" 2>/dev/null
  echo "$OUT/$out"
}

# Board frames: every board in 2 pieces (beds of 195 mm and more) and in 3 pieces (180 mm beds).
# Each takes a while (the ornaments), so they run in parallel.
frame() { # board pieces index part
  local out="$OUT/board-$1-${2}pc-$4-$(($3 + 1)).stl"
  openscad --export-format binstl -o "$out" -D "board=\"$1\"" -D "pieces=$2" -D "index=$3" -D "part=\"$4\"" board-frame.scad 2>/dev/null
  echo "$out"
}
export -f frame; export OUT
for board in liberal fascist communist; do
  for n in 2 3; do
    for i in $(seq 0 $((n - 1))); do
      for part in tray lid; do echo "$board $n $i $part"; done
    done
  done
done | xargs -P "$(nproc)" -L 1 bash -c 'frame "$@"' _

for part in front back stand; do
  scad "placard-$part.stl" placard.scad -D "part=\"$part\""
done
scad "election-tracker-token.stl" token.scad
scad "board-connector.stl" board-frame.scad -D 'part="connector"'
