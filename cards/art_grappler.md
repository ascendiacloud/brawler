# art_grappler: the grappler

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect grappler idle`

**The idea.** A grappler with short braided hair and shaved sides, a dark blue top and trousers with a yellow and red stripe, red open gloves, white wrist tape and a white belt with a knot. Players look at him for hours, so what matters is that nothing blinks or crumbles while he moves.

**Order of work**, with the number of frames (39 moves, 551 frames):

1. Seen all the time: `idle` (10), `walk` (11), `walk_back` (11), `guard` (10), `punch_light` (9), `punch_medium` (15), `punch_heavy` (19), `kick_light` (10), `kick_medium` (15), `kick_heavy` (25), `jump` (22), `hurt_head` (10), `hurt_body` (10).
2. Then: `air_kick` (13), `air_punch` (13), `elbow` (7), `fall` (15), `get_up` (32), `guard_low` (13), `jump_start` (5), `knee` (5), `land` (6), `low_kick_heavy` (25), `low_kick_light` (10), `low_kick_medium` (15), `low_punch_heavy` (20), `low_punch_light` (10), `low_punch_medium` (13), `slip` (27), `special_a` (36), `special_b` (26), `special_c` (16), `stop` (5), `win` (25).
3. Drawn in another session, with thousands of colours instead of the 425 of the palette (`"colors": "own"`): `crouch` (4), `let_go` (6), `parry` (5), `run` (16), `throw` (6). Here
   also look for a different skin tone, line thickness or face against `idle`.

**Where to begin.** We already know of these, all still open:

- The stripe: yellow outside, red inside, two clean bands. It breaks into speckles or loses a band in `run` 3 to 5 and 13, `crouch` 1 to 3, `kick_heavy` 6, `jump` 7, 10 and 11. This is what blinks most.
- `jump`, frame 8: he grows and opens the hand between two frames where he is smaller and closed (7 and 9).
- `special_b`, frame 5: he sinks suddenly for a single frame (20 % lower than 4 and 6).
- `run`, frame 8: the stripe of the hair and the ear change against 7.
- Small see-through spots: `hurt_head` 5 at [85, 133, 7, 6], `air_punch` 0 and 11 at [234, 234, 7, 9], `special_a` 17 at [313, 236, 4, 7], `low_kick_medium` 9 at [153, 188, 4, 6].

**What to check in every move of this character.** The two bands of the stripe and their order, the piping of the top, the ends of the belt, the braids, the tape on the wrists.

**What cannot happen.** A changed face. A different style. A blow that lands on another tick. A repair that you did not look at in `compare`.

**What to look at in the film.** The slow part: does anything blink that should not? Then the fast part: does it feel the same, only cleaner?
