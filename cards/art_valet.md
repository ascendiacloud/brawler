# art_valet: the parking attendant

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect valet walk`

**The idea.** A cheeky street parking attendant: red cap turned back, orange vest, torn denim shorts, flip-flops and a yellow cloth he throws as a weapon. He is one of the five older rivals (story mode, and the street with three or four players): often two or three
copies of him are on the screen at once, so a defect is seen three times.

**Moves**, with the number of frames, in order of work: `walk` (10), `idle` (5), `attack` (25), `hurt` (25), `fall` (15), `get_up` (32).

**Where to begin.** We already found these, all still open:

- `get_up` breathes in and out: frame 19 is 38 % bigger than its neighbours, frame 26 is 20 % bigger, 28 is 21 % smaller, 29 is 26 % bigger. The worst of this character.
- `attack`, frame 21: 22 % smaller than 20 and 22; frame 20 a little too big; frames 10 and 15 a little too small.
- `hurt`, frame 9: 25 % bigger; frame 17 bigger, 16 smaller.
- `attack`, frames 15 to 22: he threw the cloth and his shoulder is bare; in frame 23 the cloth is back in a single frame. Make it land, or come back in steps.
- Small see-through smears: `walk` frame 3 at [94, 74, 4, 6], `get_up` frame 29 at [159, 100, 4, 6], `fall` frame 4 at [86, 148, 6, 4].

**What to check in every move of this character.** The cloth (which shoulder, how many folds), the stripes of the vest, the tears of the shorts, the straps of the flip-flops.

**What cannot happen.** A changed face. A different style. A repair that you did not look at in `compare`.

**What to look at in the film.** Look at the head only: its size must never change. Then at the feet: they stay on the floor.
