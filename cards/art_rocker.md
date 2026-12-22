# art_rocker: the rocker

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect rocker idle`

**The idea.** A long-haired rocker: black shirt with a lightning bolt, blue shorts with a red stripe, striped white socks, red shoes, black wrist bands. He also plays table tennis. Players look at him for hours, so what matters is that nothing blinks or crumbles while he moves.

**Order of work**, with the number of frames (32 moves, 368 frames):

1. Seen all the time: `idle` (15), `walk` (15), `walk_back` (11), `guard` (15), `punch_light` (15), `punch_medium` (15), `punch_heavy` (13), `kick_light` (15), `kick_medium` (15), `kick_heavy` (15), `jump` (13), `hurt_head` (15).
2. Then: `air_kick` (6), `air_punch` (6), `fall` (15), `get_up` (15), `guard_low` (15), `held` (1), `jump_start` (1), `land` (4), `low_kick_heavy` (6), `low_kick_light` (15), `low_kick_medium` (15), `low_punch_heavy` (6), `low_punch_light` (15), `low_punch_medium` (15), `slip` (8), `special_a` (6), `special_b` (8), `special_c` (8), `win` (15).
3. Drawn in another session, with thousands of colours instead of the 119 of the palette (`"colors": "own"`): `run` (16). Here
   also look for a different skin tone, line thickness or face against `idle`.

**Where to begin.** We already know of these, all still open:

- `slip`: the red stripe of the shorts changes place and width at every frame, 0 to 7. `get_up` 5 and 6: the stripe and the leg change shape.
- See-through between the locks: `kick_medium` 13 and 14 at [49, 82, 9, 15], `guard_low` 0, `kick_light` 3 and 10, `get_up` 8 and 12, `hurt_head` 3.
- `kick_medium`, frames 4 to 8: the sole of the kicking shoe is darker than in the other kicks.
- `low_kick_heavy`, frame 4: the laces appear in a single frame.
- `fall`, frames 3 to 14: the body on the floor swells and shrinks while it should lie still.
- `air_kick`, `air_punch`, `low_punch_heavy`, `low_kick_heavy`: only 6 frames each. In `special_c` the little white ball in the air belongs there.

**What to check in every move of this character.** The lightning bolt (same shape, same place on the chest), the red stripe, the stripes of the socks (three), the locks, the wrist bands.

**What cannot happen.** A changed face. A different style. A blow that lands on another tick. A repair that you did not look at in `compare`.

**What to look at in the film.** The slow part: does anything blink that should not? Then the fast part: does it feel the same, only cleaner?
