# art_capoeira: the capoeira player

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect capoeira idle`

**The idea.** A capoeira player with a mane of long brown locks tied back, glasses, a dark vest, white trousers, bare feet and a green cord with two yellow tips. Players look at him for hours, so what matters is that nothing blinks or crumbles while he moves.

**Order of work**, with the number of frames (36 moves, 551 frames):

1. Seen all the time: `idle` (4), `walk` (11), `walk_back` (11), `guard` (10), `punch_light` (10), `punch_medium` (15), `punch_heavy` (25), `kick_light` (10), `kick_medium` (15), `kick_heavy` (25), `jump` (22), `hurt_head` (10), `hurt_body` (10).
2. Then: `air_kick` (15), `fall` (15), `get_up` (32), `guard_low` (13), `held` (8), `jump_start` (5), `land` (6), `low_kick_heavy` (25), `low_kick_light` (10), `low_kick_medium` (15), `low_punch_heavy` (25), `low_punch_light` (10), `low_punch_medium` (15), `slip` (25), `special_a` (25), `special_b` (38), `special_c` (16), `throw` (18), `win` (25).
3. Drawn in another session, with thousands of colours instead of the 119 of the palette (`"colors": "own"`): `break_free` (6), `lift` (4), `roll` (6), `run` (16). Here
   also look for a different skin tone, line thickness or face against `idle`.

**Where to begin.** We already know of these, all still open:

- Hair: grey see-through smears between the locks, where the background was not cut out. `punch_medium`, frames 1 and 3 to 6 (the worst: frame 3 at [41, 62, 14, 18], frame 5 at [36, 75, 11, 17]); `kick_medium` 6 and 9; `jump` 5; `special_b` 9, 11 and 12; `walk_back` 7; `low_kick_heavy` 22; `low_kick_medium` 3; `hurt_body` 5; `special_a` 24. Decide lock or hole, as in the neighbours.
- The same grey between the fingers: `hurt_head` 8 and 9 at [227, 111, 10, 8], `low_kick_light` 5, `walk` 6.
- Bright yellow specks on finger tips and toes: `low_kick_light` 5, `walk` 6, `slip` 13.
- `run`, frame 8: brown crumbs in the crotch of the white trousers; the shade of the trousers jumps between 7, 8 and 9.

**What to check in every move of this character.** The number and the tips of the locks, the two yellow tips of the cord (always two), the wrist bands, the glasses, the folds of the trousers.

**What cannot happen.** A changed face. A different style. A blow that lands on another tick. A repair that you did not look at in `compare`.

**What to look at in the film.** The slow part: does anything blink that should not? Then the fast part: does it feel the same, only cleaner?
