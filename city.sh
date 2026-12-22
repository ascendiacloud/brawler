#!/usr/bin/env bash
# The one command of the city tasks. CITY.md explains them. Needs what kit.sh needs (bash kit.sh setup).
#   bash city.sh inspect <city>        every panel in big pieces, the seams, and the animated places: build/city_<city>/
#   bash city.sh start <city> <panel>  copies panel 1, 2 or 3 to pieces/city_<city>/ for you to repair
#   bash city.sh check city_<city>     proves the delivery
#   bash city.sh compare city_<city>   each repair, the seams and the whole street, before and after: build/city_<city>/
set -u
cd "$(dirname "$0")" || exit 1
die() { echo "$*" >&2; exit 2; }
named() { [[ "${1:-}" =~ ^[a-z_][a-z0-9_]*$ ]] || die "small letters, digits and _ only: ${1:-(nothing)}"; }
VERSION=4.7.2-stable
eval "$(sed -n '/^find_godot() {/,/^}/p' kit.sh)"   # the same search as kit.sh
G="$(find_godot)" || die "Godot 4.7 not found: run  bash kit.sh setup"
run() { "$G" --headless --audio-driver Dummy --path . --script kit/city.gd -- "$@" 2>"${TMPDIR:-/tmp}/kit-city.log"; }

case "${1:-}" in
  inspect|compare) named "${2:-}"; mkdir -p build && touch build/.gdignore; run "$1" "$2" ;;
  start) named "${2:-}"; [[ "${3:-}" =~ ^[123]$ ]] || die "which panel? 1, 2 or 3"; run start "$2" "$3" ;;
  check) named "${2:-}"; run check "$2" ;;
  *) sed -n '3,6p' "$0" ;;
esac
