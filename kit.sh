#!/usr/bin/env bash
# The one command of this kit. Windows: run it in Git Bash. Mac and Linux: any terminal.
#   bash kit.sh setup                  finds Godot 4.7, or downloads the official 4.7.2 into .godot-bin/
#   bash kit.sh new <id> <kind>        starts pieces/<id>/ from the example (kind: bonus, boss, weather)
#   bash kit.sh check <id>             proves the piece, no window, no sound, under a minute
#   bash kit.sh film <id> [players]    the bot plays: build/<id>/film.mp4 and contact sheets to look at
#   bash kit.sh closeup <id> <second>  24 frames in a row from the film, to judge the motion
#   bash kit.sh play <id> [players]    play it yourself, with the keyboard
set -u
cd "$(dirname "$0")" || exit 1
VERSION=4.7.2-stable
BASE="https://github.com/godotengine/godot/releases/download/$VERSION"

die() { echo "$*" >&2; exit 2; }

find_godot() {
  local main g
  main="$(git rev-parse --git-common-dir 2>/dev/null)/.."
  for g in "${GODOT:-}" .godot-bin/godot "$main/.godot-bin/godot" \
    .godot-bin/Godot_v${VERSION}_win64_console.exe "$main/.godot-bin/Godot_v${VERSION}_win64_console.exe" \
    .godot-bin/Godot.app/Contents/MacOS/Godot "$main/.godot-bin/Godot.app/Contents/MacOS/Godot" \
    "$(command -v godot4 || true)" "$(command -v godot || true)" /Applications/Godot.app/Contents/MacOS/Godot; do
    if [ -n "$g" ] && [ -f "$g" ] && "$g" --headless --version 2>/dev/null | grep -q '^4\.7'; then
      echo "$g"
      return 0
    fi
  done
  return 1
}

setup() {
  local file sum got
  if G="$(find_godot)"; then
    echo "Godot: $G"
  else
    case "$(uname -s)" in
      Linux*) [ "$(uname -m)" = x86_64 ] || die "install Godot 4.7 and set GODOT=/path/to/it"
        file=Godot_v${VERSION}_linux.x86_64.zip
        sum=9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65 ;;
      Darwin*) file=Godot_v${VERSION}_macos.universal.zip
        sum=38aa16e5bba2083941fc5b3e54be0089bd4cc35e32415f5b9fd9a8a6a7b9818255d44532ea8ef94b5aef56c4b407c2d634fa4f657e4ebe681ebbf59b7bac69ca ;;
      *) file=Godot_v${VERSION}_win64.exe.zip
        sum=83decd58fdf67b9d657958a1ae6bf1929c20785315a81effe245874cdc57acb709bf868e00778a96984338c1b29dafdb453c6847747694621c6ecf5da2259993 ;;
    esac
    mkdir -p .godot-bin
    echo "downloading $BASE/$file"
    curl -fL --progress-bar -o .godot-bin/godot.zip "$BASE/$file" || die "download failed"
    if command -v sha512sum >/dev/null; then got="$(sha512sum .godot-bin/godot.zip)"; else got="$(shasum -a 512 .godot-bin/godot.zip)"; fi
    [ "${got%% *}" = "$sum" ] || die "the download does not match the official checksum"
    (cd .godot-bin && (unzip -qo godot.zip || tar -xf godot.zip)) || die "could not unzip"
    rm -f .godot-bin/godot.zip
    [ -f .godot-bin/Godot_v${VERSION}_linux.x86_64 ] && mv .godot-bin/Godot_v${VERSION}_linux.x86_64 .godot-bin/godot && chmod +x .godot-bin/godot
    G="$(find_godot)" || die "Godot was downloaded but does not run"
    echo "Godot: $G"
  fi
  if command -v ffmpeg >/dev/null; then echo "ffmpeg: ok"; else echo "ffmpeg: missing. check works without it; film needs it (winget install ffmpeg, brew install ffmpeg, apt install ffmpeg)"; fi
}

need() { G="$(find_godot)" || die "Godot 4.7 not found: run  bash kit.sh setup"; }
named() { [[ "${1:-}" =~ ^[a-z_][a-z0-9_]*$ ]] || die "which piece? small letters, digits and _ only"; }

case "${1:-}" in
  setup) setup ;;
  new)
    named "${2:-}"
    case "${3:-}" in bonus|boss|weather) ;; *) die "usage: bash kit.sh new <id> bonus|boss|weather" ;; esac
    [ -e "pieces/$2" ] && die "pieces/$2 already exists"
    mkdir -p "pieces/$2" && cp "pieces/_example_$3/piece.gd" "pieces/$2/piece.gd"
    echo "pieces/$2/piece.gd is a copy of the example: it already passes the check. Replace it with your own piece." ;;
  check)
    named "${2:-}"; need
    "$G" --headless --audio-driver Dummy --path . --script kit/check.gd -- "$2" 2>"${TMPDIR:-/tmp}/kit-check-$2.log" ;;
  film)
    named "${2:-}"; need
    command -v ffmpeg >/dev/null || die "ffmpeg not found"
    out="build/$2"
    mkdir -p "$out" && touch build/.gdignore && rm -f "$out"/film.* "$out"/sheet_*.png
    run=()
    if [ "$(uname -s)" = Linux ] && [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
      command -v xvfb-run >/dev/null || die "no screen here: install xvfb"
      run=(xvfb-run -a)
    fi
    ${run[@]+"${run[@]}"} "$G" --path . --resolution 960x540 --write-movie "$out/film.avi" --fixed-fps 60 -- film "$2" "${3:-2}" || die "the film failed"
    [ -s "$out/film.avi" ] || die "Godot wrote no film"
    ffmpeg -v error -y -i "$out/film.avi" -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac -movflags +faststart "$out/film.mp4" || die "ffmpeg failed"
    ffmpeg -v error -y -i "$out/film.mp4" -vf "fps=3,scale=480:-1,tile=4x4" "$out/sheet_%02d.png" || die "ffmpeg failed"
    ffmpeg -v error -y -i "$out/film.mp4" -vf "fps=1/2,scale=480:-1,tile=4x4" -frames:v 1 -q:v 5 "$out/preview.jpg" || die "ffmpeg failed"
    rm -f "$out/film.avi"
    echo "$out/film.mp4"
    ls "$out"/sheet_*.png
    echo "each sheet: 16 pictures, 3 per second, left to right. $out/preview.jpg is the one to put in pieces/$2/ for the pull request." ;;
  closeup)
    named "${2:-}"
    [ -f "build/$2/film.mp4" ] || die "film it first"
    ffmpeg -v error -y -ss "${3:-1}" -i "build/$2/film.mp4" -vf "scale=480:-1,tile=4x6" -frames:v 1 "build/$2/closeup.png" && echo "build/$2/closeup.png: 24 frames in a row, 1/60 s each" ;;
  play)
    named "${2:-}"; need
    "$G" --path . -- play "$2" "${3:-1}" ;;
  *) sed -n '3,9p' "$0" ;;
esac
