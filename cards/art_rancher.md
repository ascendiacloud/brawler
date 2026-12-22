# art_rancher: the rancher

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect rancher idle`

**The idea.** A bearded rancher in a red hat with a golden star, red neckerchief, cream shirt, grey waistcoat, wide blue trousers, a big belt buckle and boots. Players look at him for hours, so what matters is that nothing blinks or crumbles while he moves.

**Order of work**, with the number of frames (36 moves, 293 frames):

1. Seen all the time: `idle` (10), `walk` (11), `walk_back` (11), `guard` (6), `punch_light` (7), `punch_medium` (10), `punch_heavy` (13), `kick_light` (8), `kick_medium` (15), `kick_heavy` (15), `jump` (13), `hurt_head` (6), `hurt_body` (6).
2. Then: `air_kick` (6), `air_punch` (6), `fall` (6), `get_up` (7), `guard_low` (1), `jump_start` (1), `land` (4), `low_kick_heavy` (6), `low_kick_light` (6), `low_kick_medium` (7), `low_punch_heavy` (9), `low_punch_light` (6), `low_punch_medium` (7), `slip` (8), `special_a` (17), `special_b` (12), `special_c` (8), `win` (9).
3. Drawn in another session, with thousands of colours instead of the 64 of the palette (`"colors": "own"`): `break_free` (6), `held` (4), `lift` (4), `roll` (6), `run` (16). Here
   also look for a different skin tone, line thickness or face against `idle`.

**Where to begin.** We already know of these, all still open:

- See-through spots under the brim and the knot of the neckerchief: `hurt_head` 2 at [51, 91, 15, 5], `low_punch_medium` 3 at [126, 72, 14, 6], `kick_medium` 5 and 8 at [77, 69, 10, 5], `punch_heavy` 7 at [137, 69, 11, 5], `special_a` 1, `jump_start` 0, `jump` 1.
- The belt buckle changes: compare the drawing on it in `low_punch_heavy` 1 and 2, and in `kick_heavy` 2 and 8.
- `held`, `lift` and `roll`: thinner shading and another blue in the trousers, against `idle`.
- `roll`, frame 1: the belt and the waistcoat are drawn loose from the body.
- `guard_low` has a single frame, and the low blows 6 to 9: in-betweens help.

**What to check in every move of this character.** The star (five points, on the hat), the buckle, the two tips of the neckerchief, the edge of the waistcoat, the beard. In `fall` and `get_up` the hat falls off and he puts it back: that is right.

**What cannot happen.** A changed face. A different style. A blow that lands on another tick. A repair that you did not look at in `compare`.

**What to look at in the film.** The slow part: does anything blink that should not? Then the fast part: does it feel the same, only cleaner?
