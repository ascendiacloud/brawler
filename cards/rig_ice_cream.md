# rig_ice_cream: the ice cream seller

**Kind** animation. **Guide** [RIG.md](../RIG.md). **Start** `bash rig.sh inspect ice_cream walk`

**Who.** A round, rosy, happy ice cream seller in white, with a sailor cap and a blue cooler on a strap.

**How that moves.** A bouncy walk with the feet turned out, the belly first and the cooler swinging against the step. The cooler is full of ice: it takes him two beats to lift it and it pulls him through after the blow.

**Moves, in order of work:** `walk`, `heavy`, `punch`, `rush`, `guard`, `get_up`, `landing`, `hurt_head`, `hurt_body`, `launched`, `knocked_back`, `walk_back`, `brace`, `parry`.

**What we measured, all still open:**

- `walk`: a shuffle shared with the others. The turns of the body differ by 0.1 degrees on average from the courier's, and by 0.1 from the granny's. The head turns 0.0 degrees in the whole cycle.
- `heavy`: the hand travels 592 units (148 px) between frames 13 and 14. Hip, chest, head and the near arm all peak in frames 14 to 14: no order between them. Then the pose is held almost still.
- `rush`: 185 units in one frame (fist_r, 13 to 14). `punch`: 131 units (fist_r, 12 to 13).
- `get_up`: feet slide in 10 frames, and the far hand flies 164 units between frames 5 and 6 with nothing to push against.
- `landing`: the body arrives and is quiet at once: no bounce, no weight.
- In the `heavy` he swings the cooler itself (bone `accessory`; the point that hits is `tip`).

**What cannot happen.** The blow in another frame or place. A foot that slides. The same rhythm as another rival. Shaking added to look alive.

**What to look at in the film.** First the hip alone, then the head alone, then the feet. At the end, only the silhouette: is it still the ice cream seller?
