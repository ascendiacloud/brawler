# props_beach: the drawings of the beach

**Kind** new drawings inside finished pieces. **City** `rio` and `fortaleza`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`: `coconuts` first

**The idea.** Coconuts, slippers, kites, crabs and gulls, drawn in the style of the fighters, for the beach games that you already made. The games stay as they are; only what the player sees changes.

**What is ready.** 17 drawings in `art/props/beach/`, transparent around, with the size in game px:

coconut 35x42, coconut_cracked 35x42, coconut_open 72x48, coconut_gold 38x42, ball 33x34, slipper_1 33x36, slipper_2 33x36, slipper_flying 40x37, shell 36x27, gull 68x52, goal 352x160, coconut_bunch 92x90, kite_red 130x69, kite_blue 130x69, kite_torn 116x70, crab_red 260x136, crab_blue 260x136.

**What to do, piece by piece.** One pull request per piece, in this order. The number is the line of the function in `kit/main`.

| piece | function | drawing | care |
|---|---|---|---|
| `coconuts` | `_bunch` (`piece.gd` 530) | `coconut_bunch` | The bunch still shakes before it drops: turn it with the transform. |
| `coconuts` | `_nut` (`piece.gd` 570), `_falling` (`piece.gd` 639), `_fallen` (`piece.gd` 762) | `coconut`, `coconut_cracked`, `coconut_gold` | It turns while it falls. The point of the drawing is the bottom, so to turn it around its middle draw it at half its height below zero. |
| `coconuts` | `_split` (`piece.gd` 672) | `coconut_open` | The drawing holds the two halves together: use it for the first ticks, then your halves fly apart. |
| `coconuts` | `_mother_nut` (`piece.gd` 776) | `coconut` | Much larger than the drawing. If it looks soft at that size, keep yours. |
| `beach_penalty` | `_ball` (`piece.gd` 562) | `ball` | It must be seen to spin: turn it. |
| `beach_penalty` | `_slipper` (`piece.gd` 594) | `slipper_1`, `slipper_2`, `slipper_flying` | The first two stand in the sand and are the posts of the goal. The third is for the one that is knocked away. |
| `footvolley` | `_ball` (`piece.gd` 617), `_nuts` (`piece.gd` 636) | `ball`, `coconut` | The net stays by code. |
| `kite_duel` | `_kite_draw` (`piece.gd` 722) | `kite_red`, `kite_blue`; `kite_torn` when it is cut | The tail is in the drawing, so `_tail_draw` (`piece.gd` 707) must not paint a second one. Your tail moves late behind the kite and shows its speed: if the still one looks dead in the film, keep your kite with your tail. |
| `crab_race` | `_shell` (`piece.gd` 488), `_gull` (`piece.gd` 505) | `shell`, `gull` | The gull looks to the left. A negative x in the scale of the transform turns it. |
| `crab_race` | `_crab` (`piece.gd` 544) | `crab_red`, `crab_blue` | The hardest one: a single drawing, seen from the front, with the saddle. Your legs and claws show the rhythm of the race. Try the drawing with a small jump and tilt on every beat, and keep the ring that shows when to press. If the rhythm is less clear than now, keep your crab. |
| `arm_wrestling` | `_gull` (`piece.gd` 608) | `gull` | Only while it sits. |

**Not used yet:** `goal`. In `beach_penalty` the goal is made of two slippers in the sand, and that is better.

**What not to touch.** `tick`, `start`, `bot`, the points, the places, the times, and every size that a rule reads. Make the drawing fit the size that the
piece has now (the last number of `Kit.Art.put`), not the other way round. Keep by code what tells the player something: marks, rings, glows, cracks that count hits,
shadows, dust, things that spin. If a drawing says less than your shape, keep your shape and write one line about it in `NOTES.md`.

**How to prove it.** `bash kit.sh check <id>` GREEN, and the bot scores the same as before the change, to the last point: that shows that no rule moved.
Then `bash kit.sh film <id>`, look at every sheet, and put a new `preview.jpg` that shows the new drawings.

**What cannot happen.** Two tails on one kite. A crab that slides like a sticker. A ball that does not turn.

**What to look at in the film.** Things that turn: does the coconut turn around its middle? And the kite when its line is cut: one kite, torn, falling.
