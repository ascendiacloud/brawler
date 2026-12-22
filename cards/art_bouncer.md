# art_bouncer: the bouncer

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect bouncer walk`

**The idea.** A huge night club bouncer: bald, dark glasses, thick gold chain, an earpiece with a coiled wire. He grabs and claps. He is one of the five older rivals (story mode, and the street with three or four players): often two or three
copies of him are on the screen at once, so a defect is seen three times.

**Moves**, with the number of frames, in order of work: `walk` (10), `idle` (5), `attack` (25), `hurt` (25), `fall` (15), `get_up` (32).

**Where to begin.** We already found these, all still open:

- `attack`, frame 16: 37 % bigger than 15 and 17; frame 14 too big and 13 too small beside it.
- `walk`, frame 3: 18 % bigger; `get_up`, frame 15: 15 % bigger and 25: 19 % bigger; `hurt`, frames 5 and 23.
- `get_up`, frames 0 to 3: the wire of the earpiece hangs on the far side and grows; from frame 4 on it is gone from there.
- See-through smears: `hurt` frame 6 between the fingers at [121, 159, 4, 8] and frame 19 at [73, 184, 4, 6], `get_up` frame 3 at [177, 108, 5, 6].

**What to check in every move of this character.** The links of the chain, the wire, the shine on the shoes and on the head, the glasses.

**What cannot happen.** A changed face. A different style. A repair that you did not look at in `compare`.

**What to look at in the film.** Look at the head only: its size must never change. Then at the feet: they stay on the floor.
