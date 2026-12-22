# art_boxer: the boxer

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect boxer idle`

**The idea.** A boxer with long hair, green gloves, a yellow shirt and white shorts with green and yellow stripes. Players look at him for
hours, so what matters is that nothing blinks or crumbles while he moves. Repair the most seen moves first.

**Order of work**, with the number of frames:

1. Seen all the time: `idle` (10), `walk` (11), `walk_back` (11), `guard` (10), `punch_light` (10), `punch_medium` (15), `punch_heavy` (25), `kick_light` (10), `kick_medium` (15), `kick_heavy` (25), `jump` (22), `hurt_head` (10), `hurt_body` (10).
2. Then: `air_kick` (12), `air_punch` (12), `fall` (15), `get_up` (32), `guard_low` (13), `jump_start` (5), `land` (6), `low_kick_heavy` (25), `low_kick_light` (10), `low_kick_medium` (15), `low_punch_heavy` (25), `low_punch_light` (10), `low_punch_medium` (15), `special_a` (25), `special_b` (44), `special_c` (16), `win` (23).
3. Drawn in another session, with thousands of colours instead of the 64 of the palette (`"colors": "own"`): `break_free` (6), `held` (4), `lift` (4), `roll` (6), `run` (16), `slip` (6), `stop` (3), `throw` (6). Here
   also look for a different skin tone, line thickness or face against `idle`.

**Where to begin.** We already know of these, all still open:

- `kick_heavy`, frames 4 and 5: crumbs of hair floating beside the arm; frame 19: another one, smaller.
- `punch_heavy`, frames 10 and 12: a few pale pixels on the edge. Frames 6 and 7 are repaired in `pieces/_example_art`: start from
  that file and keep its three entries.
- `kick_medium`, frames 7 and 8, and `jump`, frame 10: see-through smears, like the one of the example (`inspect` gives the boxes).
- Pale specks on the outline of the hair in many moves.

**What to check in every move of this character.** The locks of hair (their number and their tips), the shine on the gloves, the stripes of the
shorts, the laces and the stripe of the boots, the beard and the eye.

**What cannot happen.** A changed face. A different style. A blow that lands on another tick. A repair that you did not look at in `compare`.

**What to look at in the film.** The slow part: does anything blink that should not? Then the fast part: does it feel the same, only cleaner?
