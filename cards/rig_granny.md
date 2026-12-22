# rig_granny: the grandmother

**Kind** animation. **Guide** [RIG.md](../RIG.md). **Start** `bash rig.sh inspect granny walk`

**Who.** A grandmother in an apron with big grey curls, an orange scarf and a black iron pan. Small, bent, and the most dangerous.

**How that moves.** Tiny quick steps with a stiff back, one hand almost on the hip. Then the pan: it is too heavy for her, so she turns the whole body to throw it, and it drags her half a step. When she gets up, one knee complains.

**Moves, in order of work:** `walk`, `heavy`, `punch`, `rush`, `guard`, `get_up`, `landing`, `hurt_head`, `hurt_body`, `launched`, `knocked_back`, `walk_back`, `brace`, `parry`.

**What we measured, all still open:**

- `walk`: a shuffle shared with the others. The turns of the body differ by 0.1 degrees on average from the ice cream's, and by 0.2 from the courier's. The head turns 0.0 degrees in the whole cycle.
- `heavy`: the hand travels 416 units (104 px) between frames 13 and 14. Hip, chest, head and the near arm all peak in frames 14 to 15: no order between them. Then the pose is held almost still.
- `rush`: 179 units in one frame (fist_r, 13 to 14). `punch`: 80 units (fist_l, 12 to 13).
- `get_up`: feet slide in 10 frames, and the far hand flies 159 units between frames 5 and 6 with nothing to push against.
- `landing`: the body arrives and is quiet at once: no bounce, no weight.
- The pan (slot `pan`, point `tip`) hits in the `heavy`. In the `walk` the far knee snaps where the loop closes, the sharpest snap of all nine walks (34 units).

**What cannot happen.** The blow in another frame or place. A foot that slides. The same rhythm as another rival. Shaking added to look alive.

**What to look at in the film.** First the hip alone, then the head alone, then the feet. At the end, only the silhouette: is it still the grandmother?
