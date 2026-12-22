# rig_grill: the barbecue man

**Kind** animation. **Guide** [RIG.md](../RIG.md). **Start** `bash rig.sh inspect grill walk`

**Who.** A bald uncle in a red apron, flowered shorts and socks with sandals, with a skewer of meat in the hand.

**How that moves.** He walks with the belly and the skewer upright, careful not to drop the meat. The `heavy` is a fencing thrust by a man who has had two beers: grand and a bit too long. Sitting up is hard, so give `get_up` its struggle.

**Moves, in order of work:** `walk`, `heavy`, `punch`, `rush`, `guard`, `get_up`, `landing`, `hurt_head`, `hurt_body`, `launched`, `knocked_back`, `walk_back`, `brace`, `parry`.

**What we measured, all still open:**

- `walk`: a shuffle shared with the others. The turns of the body differ by 0.1 degrees on average from the bodybuilder's, and by 0.2 from the docker's. The head turns 0.0 degrees in the whole cycle.
- `heavy`: the hand travels 506 units (126 px) between frames 13 and 14. Hip, chest, head and the near arm all peak in frames 14 to 15: no order between them. Then the pose is held almost still.
- `rush`: 215 units in one frame (fist_r, 13 to 14). `punch`: 77 units (fist_l, 11 to 12).
- `get_up`: feet slide in 10 frames, and the far hand flies 201 units between frames 5 and 6 with nothing to push against.
- `landing`: the body arrives and is quiet at once: no bounce, no weight.
- The skewer (slot `skewer`, point `tip`) hits in the `heavy`. After `hurt_head` and `hurt_body` it jumps, because their last frame is 171 units away from the guard: end them in the guard.

**What cannot happen.** The blow in another frame or place. A foot that slides. The same rhythm as another rival. Shaking added to look alive.

**What to look at in the film.** First the hip alone, then the head alone, then the feet. At the end, only the silhouette: is it still the barbecue man?
