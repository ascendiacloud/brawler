# art_drifter: the drifter

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect drifter idle`

**The idea.** A wandering traveller with brown hair, an orange scarf in the wind, a cream shirt with rolled sleeves, a green waistcoat with an orange edge, moss green trousers, brown gloves and boots. Players look at him for hours, so what matters is that nothing blinks or crumbles while he moves.

**Order of work**, with the number of frames (36 moves, 460 frames):

1. Seen all the time: `idle` (10), `walk` (15), `walk_back` (15), `guard` (10), `punch_light` (15), `punch_medium` (15), `punch_heavy` (15), `kick_light` (15), `kick_medium` (17), `kick_heavy` (15), `jump` (14), `hurt_head` (15).
2. Then: `air_kick` (15), `air_punch` (15), `fall` (15), `get_up` (15), `guard_low` (11), `held` (15), `jump_start` (1), `land` (9), `low_kick_heavy` (15), `low_kick_light` (15), `low_kick_medium` (15), `low_punch_heavy` (15), `low_punch_light` (15), `low_punch_medium` (15), `slip` (15), `special_a` (15), `special_b` (15), `special_c` (15), `win` (16).
3. Drawn in another session, with thousands of colours instead of the 127 of the palette (`"colors": "own"`): `break_free` (6), `lift` (4), `roll` (6), `run` (8), `stop` (3). Here
   also look for a different skin tone, line thickness or face against `idle`.

**Where to begin.** We already know of these, all still open:

- `break_free` and `roll`: the trousers are brown; everywhere else they are moss green. Take the colour from `idle`.
- `break_free`, frame 3: a frayed pale tuft hangs under the scarf at [81, 87, 8, 9].
- `roll`, frame 0: a pale crumb on the edge at [106, 239, 13, 5].
- `low_punch_light`, frame 11: a loose crumb of hair at [157, 44, 3, 3].
- `special_b`, frame 6: he is taller for a single frame.
- `run`: only 8 frames, fewer than all the others. In-betweens help here more than anywhere.

**What to check in every move of this character.** The two tips of the scarf, the orange edge and the buttons of the waistcoat, the buckle, the colour of the trousers, the cuffs.

**What cannot happen.** A changed face. A different style. A blow that lands on another tick. A repair that you did not look at in `compare`.

**What to look at in the film.** The slow part: does anything blink that should not? Then the fast part: does it feel the same, only cleaner?
