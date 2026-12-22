# rig_valet: the parking attendant

**Kind** animation. **Guide** [RIG.md](../RIG.md). **Start** `bash rig.sh inspect valet walk`

**Who.** A cheeky street parking attendant: red cap turned back, orange vest, denim shorts, flip-flops, a yellow cloth on the shoulder. Thin, quick, always selling something. He never stands straight and never hurries.

**How that moves.** Everything he does is a bluff. The `heavy` starts as a wave of the hand; `get_up` is a man who fell on purpose. The cloth is late in every move.

**Moves, in order of work:** `walk`, `heavy`, `punch`, `rush`, `guard`, `get_up`, `landing`, `hurt_head`, `hurt_body`, `launched`, `knocked_back`, `walk_back`, `brace`, `parry`.

**What we measured, all still open:**

- `walk`: a shuffle shared with the others. The turns of the body differ by 0.5 degrees on average from the skater's, and by 0.7 from the courier's. The head turns 0.0 degrees in the whole cycle.
- `heavy`: the hand travels 406 units (101 px) between frames 14 and 15. Hip, chest, head and the near arm all peak in frames 14 to 15: no order between them. Then the pose is held almost still.
- `rush`: 188 units in one frame (fist_r, 13 to 14). `punch`: 86 units (fist_r, 14 to 15).
- `get_up`: feet slide in 10 frames, and the far hand flies 172 units between frames 5 and 6 with nothing to push against.
- `landing`: the body arrives and is quiet at once: no bounce, no weight.
- The solved example is his `walk`: copy it to `pieces/rig_valet/` or make a better one. `walk_back` still needs the same spirit: backing away with open palms, "easy, boss".

**What cannot happen.** The blow in another frame or place. A foot that slides. The same rhythm as another rival. Shaking added to look alive.

**What to look at in the film.** First the hip alone, then the head alone, then the feet. At the end, only the silhouette: is it still the parking attendant?
