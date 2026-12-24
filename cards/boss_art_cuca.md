# boss_art_cuca: the drawings of the old witch of the swamp

**Kind** new drawings inside a finished boss. **City** `santos`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`

**The idea.** Your Cuca has a good fight: the pot, the puddles, the lullaby, the moment when she turns her back. Now she has a body drawn frame by frame: the alligator with yellow hair, a purple shawl and a patched red skirt.

**What is ready.** `art/bosses/cuca/`: 138 frames in 9 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

| move | ticks | what it is |
|---|---|---|
| `walk` | 112, loop | 208 px per turn of the loop |
| `stop` | 34 | from the walk to standing |
| `idle` | 84, loop | standing, breathing |
| `swipe` | 78 | one paw lands on tick 40, the other on tick 60 |
| `tail` | 84 | turns round, the tail lands on 47 |
| `hurt` | 43 | a blow taken |
| `dizzy` | 32, loop | tongue out, weak |
| `fall` | 69 | lands on 43 |
| `get_up` | 57 | the body ends 40 px behind the place where the fall began |

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| idle, standing | `idle` |
| idle with `s.pace` | `walk`. Make its ticks follow the ground she covers, so that the feet do not slide |
| stir, done | `tail` held on tick 42: her back is to the player. Move it a little with the transform and keep your ladle and your rays. This is the moment to hit her, so it must be the clearest one |
| singed | `dizzy`, with your smoke |
| phase | `hurt`, then `idle` |
| defeat | `fall`, lying there until your change into the lizard |

**The attacks.** The numbers of `moves()` do not change; the drawing follows them. Up to the end of your warning, play the drawing faster or slower, so that
our blow lands on your first dangerous tick:

```gdscript
func _beat(t: int, hit: int, warn: int) -> int:      # hit: tick of the blow in the drawing. warn: your warning
	return hit * t / warn if t < warn else hit + t - warn
```

| attack | drawing |
|---|---|
| claw (30) | `swipe`, `_beat(b.t, 40, 30)`. Your two scratches begin on ticks 28 and 44; our second paw lands 20 ticks after the first, so move only the drawing of the second scratch to it |
| tail (42) | `tail`, `_beat(b.t, 47, 42)` |
| potion (52) | for now `swipe`, `_beat(b.t, 40, 52)`: the arm goes back and throws. Your blob leaves the paw |
| lullaby (52) | for now `idle`, slower, rocking with the transform, with your moons |
| spit (54) | for now `idle`, leaning back and then forward with the transform; your spit leaves the mouth |
| boil (82) | for now `swipe` held on tick 21, the arm up, until the warning ends; then the rest of the move |

Where we have no drawing of our own yet, the table says which pose to use for now. When the real one arrives, only that name changes. Write those attacks in `NOTES.md`.

**What stays by code.** The pot, the ladle, the puddles, the blobs, the moons, the smoke, the lizard, `_scratch`, and the dust of `_sweep`.

**Care.** In `piece.gd`, `_boss` (652) calls `_body` (723): replace that call. Our `tail` turns round by itself, so take `p.spin` out of the width (line 667), or she becomes a thin strip in the middle of the blow: we tried it and saw it. In `_sweep` keep the dust and take out the three arcs if they no longer follow the tail.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check cuca` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** A second paw that seems to hit where there is no danger. Feet that slide. A back turned to the player that he does not notice.

**What to look at in the film.** The stir: with the sound off, do you see that it is time to run to her? And the claw: paw, scratch and red floor on the same tick.
