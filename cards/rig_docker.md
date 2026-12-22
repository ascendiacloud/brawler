# rig_docker: the docker

**Kind** animation. **Guide** [RIG.md](../RIG.md). **Start** `bash rig.sh inspect docker walk`

**Who.** A bearded docker in a striped shirt, yellow dungarees, a blue cap and red gloves, with a rope at the belt. Shoulders like a door.

**How that moves.** He walks as if he carried a sack: low, wide, each step pressed into the floor, the arms hanging in front. In the `rush` the shoulder is the weapon. In `brace` and `parry` he is a wall: the feet grip, the body gives 2 frames and comes back.

**Moves, in order of work:** `walk`, `heavy`, `punch`, `rush`, `guard`, `get_up`, `landing`, `hurt_head`, `hurt_body`, `launched`, `knocked_back`, `walk_back`, `brace`, `parry`.

**What we measured, all still open:**

- `walk`: a shuffle shared with the others. The turns of the body differ by 0.1 degrees on average from the bouncer's, and by 0.1 from the bodybuilder's. The head turns 0.0 degrees in the whole cycle.
- `heavy`: the hand travels 441 units (110 px) between frames 14 and 15. Hip, chest, head and the near arm all peak in frames 14 to 15: no order between them. Then the pose is held almost still.
- `rush`: 231 units in one frame (fist_r, 13 to 14). `punch`: 150 units (fist_r, 12 to 13).
- `get_up`: feet slide in 10 frames, and the far hand flies 197 units between frames 5 and 6 with nothing to push against.
- `landing`: the body arrives and is quiet at once: no bounce, no weight.
- His `heavy` has the most abrupt change of speed of all nine (649 units).

**What cannot happen.** The blow in another frame or place. A foot that slides. The same rhythm as another rival. Shaking added to look alive.

**What to look at in the film.** First the hip alone, then the head alone, then the feet. At the end, only the silhouette: is it still the docker?
