# art_courier: the delivery rider

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect courier walk`

**The idea.** A delivery rider who attacks head first with the helmet: red helmet with a clear visor, red jacket with white stripes, a big red box on his back. He is one of the five older rivals (story mode, and the street with three or four players): often two or three
copies of him are on the screen at once, so a defect is seen three times.

**Moves**, with the number of frames, in order of work: `walk` (10), `idle` (5), `attack` (25), `hurt` (25), `fall` (15), `get_up` (32).

**Where to begin.** We already found these, all still open:

- `walk`, frame 8: the whole body is 17 % bigger and 13 % taller than 7 and 9. It shows at every step he takes, so it comes first.
- `get_up`, frame 20: 13 % bigger; `hurt`, frame 18: 13 % smaller.
- Small see-through smears: `get_up` frame 27 at [151, 104, 4, 5], `hurt` frame 6 at [112, 141, 4, 4].

**What to check in every move of this character.** The shine and the angle of the visor, the number of white stripes on the sleeve, the size of the box, the laces.

**What cannot happen.** A changed face. A different style. A repair that you did not look at in `compare`.

**What to look at in the film.** Look at the head only: its size must never change. Then at the feet: they stay on the floor.
