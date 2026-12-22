# art_gentleman: the gentleman

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect gentleman idle`

**The idea.** A gentleman with a moustache and a white streak in his dark hair: purple suit, teal lapels, red bow tie, a golden pin and a ring. Players look at him for hours, so what matters is that nothing blinks or crumbles while he moves.

**Order of work**, with the number of frames (36 moves, 325 frames):

1. Seen all the time: `idle` (15), `walk` (15), `walk_back` (15), `guard` (15), `punch_light` (7), `punch_medium` (10), `punch_heavy` (13), `kick_light` (8), `kick_medium` (15), `kick_heavy` (15), `jump` (13), `hurt_head` (6).
2. Then: `air_kick` (6), `air_punch` (6), `fall` (6), `get_up` (8), `guard_low` (15), `jump_start` (1), `land` (4), `low_kick_heavy` (6), `low_kick_light` (6), `low_kick_medium` (6), `low_punch_heavy` (6), `low_punch_light` (6), `low_punch_medium` (6), `slip` (8), `special_a` (9), `special_b` (12), `special_c` (8), `win` (15).
3. Drawn in another session, with thousands of colours instead of the 128 of the palette (`"colors": "own"`): `break_free` (6), `enter` (8), `held` (4), `lift` (4), `roll` (6), `run` (16). Here
   also look for a different skin tone, line thickness or face against `idle`.

**Where to begin.** We already know of these, all still open:

- `punch_medium`, frames 2 to 5, and `punch_heavy`, frame 6: the head and the whole man are bigger than in the frames before and after. In `punch_heavy` frame 6 covers 25 % more than 5 and 7.
- `held`, `lift`, `enter`, `break_free` and `roll`: the purple is lighter and flatter than in `idle`.
- The ring and the golden pin come and go: compare the hand and the lapel through all of `walk`.
- `fall`, frame 2: see-through at [179, 234, 8, 12] and [167, 190, 7, 9]. `win` 13 and 14, behind the ear, at [107, 84, 5, 9]. `walk` 14, on the lapel, at [196, 130, 5, 16]. `punch_medium` 3, under the arm, at [214, 90, 11, 4].
- Many of his moves have only 6 to 8 frames (`air_kick`, `air_punch`, `fall`, all the low blows, `get_up`): good places for in-betweens.

**What to check in every move of this character.** The white streak, the buttons on the sleeve (three), the pin, the ring, the bow tie, the tail of the coat.

**What cannot happen.** A changed face. A different style. A blow that lands on another tick. A repair that you did not look at in `compare`.

**What to look at in the film.** The slow part: does anything blink that should not? Then the fast part: does it feel the same, only cleaner?
