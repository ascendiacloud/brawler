# rig_courier: the delivery rider

**Kind** animation. **Guide** [RIG.md](../RIG.md). **Start** `bash rig.sh inspect courier walk`

**Who.** A delivery rider in a red padded jacket, with a big closed helmet and a red box on his back. The head and the box are heavy, the legs are tired, and he is late.

**How that moves.** Short fast steps, leaning forward, and the box bumps on his back half a step late (bone `accessory`). In the `rush` the helmet is the weapon: the neck goes first. When he falls, he falls on the box and rolls off it.

**Moves, in order of work:** `walk`, `heavy`, `punch`, `rush`, `guard`, `get_up`, `landing`, `hurt_head`, `hurt_body`, `launched`, `knocked_back`, `walk_back`, `brace`, `parry`.

**What we measured, all still open:**

- `walk`: a shuffle shared with the others. The turns of the body differ by 0.1 degrees on average from the ice cream's, and by 0.2 from the granny's. The head turns 0.0 degrees in the whole cycle.
- `heavy`: the hand travels 410 units (102 px) between frames 14 and 15. Hip, chest, head and the near arm all peak in frames 14 to 15: no order between them. Then the pose is held almost still.
- `rush`: 195 units in one frame (fist_r, 13 to 14). `punch`: 87 units (fist_r, 14 to 15).
- `get_up`: feet slide in 10 frames, and the far hand flies 177 units between frames 5 and 6 with nothing to push against.
- `landing`: the body arrives and is quiet at once: no bounce, no weight.

**What cannot happen.** The blow in another frame or place. A foot that slides. The same rhythm as another rival. Shaking added to look alive.

**What to look at in the film.** First the hip alone, then the head alone, then the feet. At the end, only the silhouette: is it still the delivery rider?
