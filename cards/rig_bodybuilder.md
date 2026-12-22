# rig_bodybuilder: the bodybuilder

**Kind** animation. **Guide** [RIG.md](../RIG.md). **Start** `bash rig.sh inspect bodybuilder walk`

**Who.** A tall bodybuilder with a long purple ponytail, a top with a lightning bolt and wide magenta trousers. She trains more than you.

**How that moves.** Proud and springy: chest up, light on the toes, a flex at the end of each step. The ponytail draws the curve of every move, two or three frames late. In the `heavy` the power comes from the floor: legs, hip, then the two arms.

**Moves, in order of work:** `walk`, `heavy`, `punch`, `rush`, `guard`, `get_up`, `landing`, `hurt_head`, `hurt_body`, `launched`, `knocked_back`, `walk_back`, `brace`, `parry`.

**What we measured, all still open:**

- `walk`: a shuffle shared with the others. The turns of the body differ by 0.1 degrees on average from the grill's, and by 0.1 from the docker's. The head turns 0.0 degrees in the whole cycle.
- `heavy`: the hand travels 508 units (127 px) between frames 13 and 14. Hip, chest, head and the near arm all peak in frames 14 to 15: no order between them. Then the pose is held almost still.
- `rush`: 231 units in one frame (fist_r, 13 to 14). `punch`: 190 units (fist_r, 12 to 13).
- `get_up`: feet slide in 10 frames, and the far hand flies 201 units between frames 5 and 6 with nothing to push against.
- `landing`: the body arrives and is quiet at once: no bounce, no weight.
- The ponytail is the bone `tail`. Her attacks start 36 units away from the guard: you may start them in the guard itself.

**What cannot happen.** The blow in another frame or place. A foot that slides. The same rhythm as another rival. Shaking added to look alive.

**What to look at in the film.** First the hip alone, then the head alone, then the feet. At the end, only the silhouette: is it still the bodybuilder?
