#!/usr/bin/env bash
# The one command of the drawing tasks. ART.md explains them. Needs what kit.sh needs (bash kit.sh setup).
#   bash art.sh inspect <character> <move>   every frame big and numbered in build/, and a list of suspicious places
#   bash art.sh start <character> <move>     copies the strip to pieces/art_<character>/ for you to repair
#   bash art.sh check art_<character>        proves the delivery
#   bash art.sh compare art_<character> <move>   before and after, side by side: build/art_<character>/<move>.mp4
set -u
cd "$(dirname "$0")" || exit 1
die() { echo "$*" >&2; exit 2; }
named() { [[ "${1:-}" =~ ^[a-z_][a-z0-9_]*$ ]] || die "small letters, digits and _ only: ${1:-(nothing)}"; }
VERSION=4.7.2-stable
eval "$(sed -n '/^find_godot() {/,/^}/p' kit.sh)"   # the same search as kit.sh
G="$(find_godot)" || die "Godot 4.7 not found: run  bash kit.sh setup"
run() { "$G" --headless --audio-driver Dummy --path . --script kit/art.gd -- "$@" 2>"${TMPDIR:-/tmp}/kit-art.log"; }

case "${1:-}" in
  inspect|start) named "${2:-}"; named "${3:-}"; mkdir -p build && touch build/.gdignore; run "$1" "$2" "$3" ;;
  check) named "${2:-}"; run check "$2" ;;
  compare)
    named "${2:-}"; named "${3:-}"
    command -v ffmpeg >/dev/null || die "ffmpeg not found"
    mkdir -p build && touch build/.gdignore
    run compare "$2" "$3" || die "compare failed"
    ffmpeg -v error -y -f concat -safe 0 -i "build/$2/$3.txt" -vf "fps=60,format=yuv420p" -c:v libx264 -crf 14 -movflags +faststart "build/$2/$3.mp4" || die "ffmpeg failed"
    rm -rf "build/$2/$3_steps" "build/$2/$3.txt"
    echo "build/$2/$3.mp4: left before, right after; three times at the speed of the game, then twice six times slower" ;;
  *) sed -n '3,6p' "$0" ;;
esac
