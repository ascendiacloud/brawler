# Repairing the drawings of a fighter

Real drawings of the game, one strip per move, in `art/<character>/`. They were drawn in many sessions and have small
defects that show in motion. Your job is to find them, repair them inside the frame, and add an in-between where the
motion skips. The characters have code names. The drawings may be used only to contribute here (`LICENSE`, section 6).

## Paste this into Claude Code

```text
In the brawler-bonus-kit repository, repair the drawings of one fighter without asking me anything.
1. If there is no clone yet: gh repo fork davidluky/brawler-bonus-kit --clone. If there is no remote called kit:
   git remote add kit https://github.com/davidluky/brawler-bonus-kit. Then git fetch kit, then git worktree add ../art-boxer -b art/boxer kit/main, enter it, run: bash kit.sh setup
2. Read ART.md and cards/art_boxer.md, and look at the finished example: pieces/_example_art.
3. For each move of the card: bash art.sh inspect boxer <move>, open every picture it makes and LOOK at every frame. The
   list it prints is only suspicions. Write down each real defect with its frame number.
4. bash art.sh start boxer <move>, repair the strip with a script of your own kept outside the repository, list each
   repair in the .json, run bash art.sh check art_boxer until it is GREEN, then bash art.sh compare art_boxer <move> and look at it.
5. Work one move to the end before the next. Open a pull request every five moves, with the before and after of the best repair
   described. Change nothing outside pieces/art_boxer/.
```

## What is in a strip

`punch_heavy.png` holds all the frames side by side, each `frame[0]` x `frame[1]` px, counted from 0. The pivot is the same
point in every frame: the floor under the body. In `punch_heavy.json`:

- `play`: [frame, ticks] in the order shown, 60 ticks per second. 0 ticks: today the game has no time to show that frame.
- `contact_frames`, `hit_ticks`: when the blow hurts.
- `ticks_are`: "game", or a note when the real pace follows the distance walked or the height of the jump.
- `colors`: "palette" means every colour is one of `palette.json`; "own" means the strip was never reduced to it.

## The defects to look for

| kind | what it looks like |
|---|---|
| `broken outline` | the dark line opens, doubles, or a part has no line |
| `loose pixel` | crumbs away from the body |
| `light edge` | pale or coloured pixels left from a cut-out background |
| `flicker` | a stripe, a shine or a colour that comes and goes between neighbours |
| `sliding foot` | a planted foot that moves while the body does not travel |
| `swapped limb` | the near arm becomes the far arm from one frame to the next |
| `jumping limb` | a hand, a knee or a lock of hair that teleports |
| `changing face` | eyes, beard or nose that change shape |
| `changing size` | the whole body is bigger or smaller than in the frames around it |
| `missing part` | something erased, transparent, or painted where there should be nothing |
| `other` | say what |

Compare each frame with the one before and the one after: a thing that is different in one frame only is a defect; a thing that
moves along a curve is animation. Do not smooth, sharpen, repaint or "improve" the style. The best repair is small.

In the rivals the faintest pixels of the edge still carry the green of the old background. When you scale or move a part, multiply the
colour by the opacity first (premultiplied alpha), or that green spreads.

A body that changes size is repaired by scaling that frame about the pivot until the head and the feet match its neighbours, then cleaning the
edge. Its box is the whole figure, and it is the one repair that may touch the whole frame.

## What you deliver

In `pieces/art_<character>/`, only `.png` and `.json`: the repaired strip and its list. `start` creates both.

```json
{"character": "boxer", "move": "punch_heavy",
 "defects": [{"frame": 6, "kind": "missing part", "box": [169, 74, 19, 27], "what": "grey smear between neck and glove"}],
 "added": [{"between": [7, 8], "why": "the glove travels 60 px in one frame"}],
 "play": [[0, 2], [1, 1]]}
```

- `box` is [x, y, width, height] inside the frame. Pixels may change only inside the boxes. Keep them tight.
- New frames go at the end of the strip, after the originals, in the order of `added`. `play` shows them where they belong:
  `[[7, 1], [25, 1], [8, 2]]`. The blow must land on the same tick and the move must last the same number of ticks.
- You may use an image generator for a new frame if the result passes the check and looks like its neighbours at twice the size.

## What `check` proves

Same frame size and pivot. No change outside the boxes. Only colours of the original: exactly for
the fighters with a palette (tolerance 0); for the rivals, painted in thousands of colours, at most one step of 8 (of 256) per channel away. Half-transparent
pixels (opacity under 240 of 255) only on the edge, at most 4 px deep, as in the originals. Feet on the same ground line (1 px). Same length and same
hit tick. The files in `art/` untouched. It cannot see beauty: that is your eye, with `inspect` and `compare`.
