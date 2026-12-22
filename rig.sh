#!/usr/bin/env bash
# The one command of the animation tasks. RIG.md explains them. Needs what kit.sh needs (bash kit.sh setup).
#   bash rig.sh inspect <character> <move>       every frame and the paths of hands and feet in build/, and the numbers of the motion
#   bash rig.sh start <character> <move>         copies the move to pieces/rig_<character>/ for you to change
#   bash rig.sh make <script.gd>                 runs a script of yours that writes the keys (model: kit/rig_example.gd)
#   bash rig.sh check rig_<character>            proves the delivery
#   bash rig.sh inspect rig_<character> <move>   the pictures and numbers of your version
#   bash rig.sh compare rig_<character> <move>   before and after, side by side: build/rig_<character>/<move>.mp4
set -u
cd "$(dirname "$0")" || exit 1
die() { echo "$*" >&2; exit 2; }
named() { [[ "${1:-}" =~ ^[a-z_][a-z0-9_]*$ ]] || die "small letters, digits and _ only: ${1:-(nothing)}"; }
VERSION=4.7.2-stable
eval "$(sed -n '/^find_godot() {/,/^}/p' kit.sh)"   # the same search as kit.sh
G="$(find_godot)" || die "Godot 4.7 not found: run  bash kit.sh setup"
LOG="${TMPDIR:-/tmp}/kit-rig.log"
quiet() { "$G" --headless --audio-driver Dummy --path . --script "$@" 2>"$LOG"; }
drawn() {   # pictures need a real window: it is small and closes by itself
  local on=()
  if [ "$(uname -s)" = Linux ] && [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    command -v xvfb-run >/dev/null || die "no screen here: install xvfb"
    on=(xvfb-run -a)
  fi
  mkdir -p build && touch build/.gdignore
  ${on[@]+"${on[@]}"} "$G" --audio-driver Dummy --resolution 320x180 --path . --script kit/rig_tool.gd -- "$@" 2>"$LOG" | grep -v -e '^Godot Engine' -e '^OpenGL API' -e '^$'
  return "${PIPESTATUS[0]}"
}

case "${1:-}" in
  inspect) named "${2:-}"; named "${3:-}"; drawn inspect "$2" "$3" ;;
  start) named "${2:-}"; named "${3:-}"; quiet kit/rig_tool.gd -- start "$2" "$3" ;;
  make) [ -f "${2:-}" ] || die "which script?"; quiet "$2" || { cat "$LOG" >&2; exit 1; }; cat "$LOG" >&2 ;;
  check) named "${2:-}"; quiet kit/rig_tool.gd -- check "$2" ;;
  compare)
    named "${2:-}"; named "${3:-}"
    command -v ffmpeg >/dev/null || die "ffmpeg not found"
    drawn compare "$2" "$3" || die "compare failed"
    ffmpeg -v error -y -f concat -safe 0 -i "build/$2/$3.txt" -vf "fps=60,format=yuv420p" -c:v libx264 -crf 16 -movflags +faststart "build/$2/$3.mp4" || die "ffmpeg failed"
    rm -rf "build/$2/$3_steps" "build/$2/$3.txt"
    echo "build/$2/$3.mp4: left before, right after; at the speed of the game, then six times slower" ;;
  *) sed -n '3,8p' "$0" ;;
esac
