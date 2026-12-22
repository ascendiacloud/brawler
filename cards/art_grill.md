# art_grill: the barbecue man

**Kind** drawings. **Guide** [ART.md](../ART.md). **Start** `bash art.sh inspect grill walk`

**The idea.** An angry barbecue cook on holiday: bald with grey sides, big moustache, red apron, flowered shorts, socks with sandals, and a skewer with meat. He is one of the five older rivals (story mode, and the street with three or four players): often two or three
copies of him are on the screen at once, so a defect is seen three times.

**Moves**, with the number of frames, in order of work: `walk` (10), `idle` (5), `attack` (25), `hurt` (25), `fall` (15), `get_up` (32).

**Where to begin.** We already found these, all still open:

- The shorts are full of holes: where the pattern had grey and purple leaves the cloth is half transparent and the street shows through. 286 spots in all six moves; the biggest are `walk` frame 3 at [66, 125, 22, 16], frame 9 at [44, 139, 12, 18] and frame 5 at [50, 144, 14, 20]. Fill them with the dark green of the cloth or one of its leaf colours, the same in every frame.
- `attack`, frame 23: 31 % smaller than its neighbours, and 22: 20 % bigger.
- `walk`, frame 7: 19 % bigger, and 8: 23 % smaller; `hurt`, frames 8, 9, 14, 15 and 16.

**What to check in every move of this character.** The flowers (number and place), the bow of the apron, the stain on the shirt, the meat on the skewer, the moustache.

**What cannot happen.** A changed face. A different style. A repair that you did not look at in `compare`.

**What to look at in the film.** Look at the head only: its size must never change. Then at the feet: they stay on the floor.
