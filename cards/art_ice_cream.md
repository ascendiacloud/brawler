# art_ice_cream: the ice cream seller

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect ice_cream walk`

**The idea.** A round, smiling ice cream seller: white cap, blue shirt, white apron, a cooler on a strap. He throws ice lollies. He is one of the five older rivals (story mode, and the street with three or four players): often two or three
copies of him are on the screen at once, so a defect is seen three times.

**Moves**, with the number of frames, in order of work: `walk` (10), `idle` (5), `attack` (25), `hurt` (25), `fall` (15), `get_up` (32).

**Where to begin.** We already found these, all still open:

- `hurt` changes size again and again: frame 4 is 31 % bigger, 5 is 23 % smaller, 18 is 27 % smaller, 19 is 50 % bigger, 20 is 24 % smaller. The worst case of all the rivals.
- `get_up`, frame 27: 16 % smaller, and 28: 19 % bigger; `attack`, frame 15: 13 % bigger.
- Pale pixels on the edge of the arm: `attack` frame 13 at [130, 101, 7, 7] and 14 at [136, 120, 5, 7]; on the cap, `hurt` frame 15 at [73, 20, 4, 3].
- Small see-through smears: `get_up` frames 5 and 7 beside the hand, `hurt` frames 2 and 3 under the cooler. (The lolly in the air in `attack` 12 to 14 is right: it was thrown).

**What to check in every move of this character.** The pink of the cheeks, the blue band of the cap, the buckle of the cooler, the side of the strap.

**What cannot happen.** A changed face. A different style. A repair that you did not look at in `compare`.

**What to look at in the film.** Look at the head only: its size must never change. Then at the feet: they stay on the floor.
