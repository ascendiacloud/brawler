# art_heavyweight: the heavyweight

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect heavyweight idle`

**The idea.** A bald, bearded heavyweight with round-shouldered strength: glasses, blue shirt with black stripes on the sleeves, dark shorts with a blue trim, orange gloves and high laced boots. Players look at him for hours, so what matters is that nothing blinks or crumbles while he moves.

**Order of work**, with the number of frames (37 moves, 546 frames):

1. Seen all the time: `idle` (10), `walk` (11), `walk_back` (11), `guard` (10), `punch_light` (10), `punch_medium` (15), `punch_heavy` (25), `kick_light` (10), `kick_medium` (15), `kick_heavy` (25), `jump` (22), `hurt_head` (10).
2. Then: `air_kick` (14), `air_punch` (14), `dizzy` (2), `fall` (15), `get_up` (32), `guard_low` (13), `held` (8), `jump_start` (5), `land` (6), `low_kick_heavy` (25), `low_kick_light` (10), `low_kick_medium` (15), `low_punch_heavy` (25), `low_punch_light` (10), `low_punch_medium` (15), `slip` (25), `special_a` (25), `special_b` (34), `special_c` (16), `win` (25).
3. Drawn in another session, with thousands of colours instead of the 126 of the palette (`"colors": "own"`): `break_free` (6), `lift` (4), `roll` (6), `run` (16), `throw` (6). Here
   also look for a different skin tone, line thickness or face against `idle`.

**Where to begin.** We already know of these, all still open:

- `jump`, frames 1, 6 and 8; `jump_start`, frames 1, 2 and 3; `slip`, frames 3, 4, 6 and 7; `low_punch_medium`, frame 2; `low_punch_heavy`, frame 1: the far lens of the glasses is half transparent, so the street shows through it. In the other frames the lens is painted. Boxes to start from: `jump` 6 at [192, 117, 4, 10], `slip` 7 at [272, 154, 5, 10]. `inspect` lists the rest: it is the most common defect of this character.
- `jump`, frame 12: grey crumbs between the legs at [139, 287, 9, 8] and under the glove at [161, 227, 8, 6].
- `run`, frames 6 to 8: a small white spark on the front thigh, over the trim of the shorts, that is not there in 5 and 9.
- `break_free`, `roll` and `throw`: compare the black sleeve stripes and the trim of the shorts with `idle`: their number and width change.

**What to check in every move of this character.** The glasses (both lenses, same shine), the number of black stripes on the sleeve, the white line of the shorts, the laces, the teeth in the beard.

**What cannot happen.** A changed face. A different style. A blow that lands on another tick. A repair that you did not look at in `compare`.

**What to look at in the film.** The slow part: does anything blink that should not? Then the fast part: does it feel the same, only cleaner?
