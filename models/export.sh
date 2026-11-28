#!/usr/bin/env bash
# Exports every printable part to models/stl/ (binary STL). Needs OpenSCAD 2021.01 or newer.
#   bash models/export.sh
# The bed size can be changed for the board frames: BED=256 bash models/export.sh
# (a frame that fits the bed whole is exported as one tray and one lid).
set -euo pipefail
cd "$(dirname "$0")"
BED="${BED:-220}"
OUT=stl
rm -f "$OUT"/*.stl
mkdir -p "$OUT"

scad() { # out.stl file.scad -D ...
  local out="$1" file="$2"; shift 2
  openscad --export-format binstl -o "$OUT/$out" "$@" "$file" 2>/dev/null
  echo "$OUT/$out"
}

for board in liberal fascist communist; do
  # 1 or 2 pieces, as board-frame.scad decides from the bed size
  tmp=$(mktemp --suffix .echo)
  openscad -D "board=\"$board\"" -D "bed=$BED" -D 'part="none"' -o "$tmp" board-frame.scad 2>/dev/null
  pieces=$(sed -n 's/^ECHO: pieces = //p' "$tmp"); rm -f "$tmp"
  for part in tray lid; do
    if [ "$pieces" = 1 ]; then
      scad "board-$board-$part.stl" board-frame.scad -D "board=\"$board\"" -D "bed=$BED" -D "part=\"$part\""
    else
      for i in $(seq 1 "$pieces"); do
        scad "board-$board-$part-$i.stl" board-frame.scad -D "board=\"$board\"" -D "bed=$BED" -D "part=\"$part\"" -D "index=$((i - 1))"
      done
    fi
  done
done

for part in front back stand; do
  scad "placard-$part.stl" placard.scad -D "part=\"$part\""
done
scad "election-tracker-token.stl" token.scad
