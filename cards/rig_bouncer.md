# rig_bouncer: the bouncer

**Kind** animation. **Guide** [RIG.md](../RIG.md). **Start** `bash rig.sh inspect bouncer walk`

**Who.** The bouncer: black shirt, gold chain, dark glasses. The biggest of the nine. He has never needed to run.

**How that moves.** The slowest rhythm of the street: wide steps, shoulders that roll, arms that do not fit beside the body. The head stays perfectly still over all of it. In the `heavy` both hands come down from above: hold them up there for a moment. `hurt_head` should hardly move him, then annoy him.

**Moves, in order of work:** `walk`, `heavy`, `punch`, `rush`, `guard`, `get_up`, `landing`, `hurt_head`, `hurt_body`, `launched`, `knocked_back`, `walk_back`, `brace`, `parry`.

**What we measured, all still open:**

- `walk`: a shuffle shared with the others. The turns of the body differ by 0.1 degrees on average from the docker's, and by 0.2 from the bodybuilder's. The head turns 0.0 degrees in the whole cycle.
- `heavy`: the hand travels 527 units (131 px) between frames 13 and 14. Hip, chest, head and the near arm all peak in frames 14 to 15: no order between them. Then the pose is held almost still.
- `rush`: 224 units in one frame (fist_r, 13 to 14). `punch`: 159 units (fist_r, 12 to 13).
- `get_up`: feet slide in 10 frames, and the far hand flies 211 units between frames 5 and 6 with nothing to push against.
- `landing`: the body arrives and is quiet at once: no bounce, no weight.

**What cannot happen.** The blow in another frame or place. A foot that slides. The same rhythm as another rival. Shaking added to look alive.

**What to look at in the film.** First the hip alone, then the head alone, then the feet. At the end, only the silhouette: is it still the bouncer?
