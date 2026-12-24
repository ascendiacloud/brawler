# boss_art_cuca: the drawings of the old witch of the swamp

**Kind** new drawings inside a finished boss. **City** `santos`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`

**The idea.** Your Cuca has a good fight: the pot, the puddles, the lullaby, the moment when she turns her back. Now she has a body drawn frame by frame: the alligator with yellow hair, a purple shawl and a patched red skirt.

**What is ready.** `art/bosses/cuca/`: 214 frames in 23 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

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
| `lullaby` | 52 | rocks a baby that is not there, eyes shut |
| `sing` | 34, loop | the arm goes out and she sings; begins right after `lullaby` |
| `stir` | 38, loop | both paws on the ladle, looking at the pot |
| `taste` | 48 | the ladle at the mouth, then she licks her lips on 24 |
| `knock` | 84 | raps with the ladle on 9, 27 and 45; the pot answers on 54 |
| `boil` | 142 | bent over, arms up on 72, down again on 88 |
| `singed` | 125 | thrown up by the blast, sits down on the floor on 24, sways, begins to stand on 96 |
| `fx_pot`, `fx_pot_swell`, `fx_pot_jump`, `fx_pot_spit`, `fx_pot_hot`, `fx_pot_tipped` | 1 each | the pot: calm, full, in the air, spitting, red hot, on its side |
| `fx_flask` | 1 | the flask she throws; the point is its middle |

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| idle, standing | `idle` |
| idle with `s.pace` | `walk`. Make its ticks follow the ground she covers, so that the feet do not slide |
| stir | `stir`, with `b.dir`: your code already turns her to the pot, so her back is to the player. Your pot stands 122 px away and the ladle reaches 54: during the stir draw her 40 px nearer to the pot, only in the drawing, coming and going over 8 ticks. Keep your rays. This is the moment to hit her, so it must be the clearest one |
| done | `taste`, `b.t * 48 / 26` |
| singed | `singed`, straight with `b.t`: 125 in both, and she stands up inside it. Your smoke stays |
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
| potion (52) | `swipe`, `_beat(b.t, 40, 26)`: the arm goes back and throws. Your blob is seen from tick 27 and lands on 52, so the paw must be in front on 26. Draw `fx_flask` in the place of the blob, turning; the puddle stays yours |
| lullaby (52) | `lullaby`, straight with `b.t`: 52 in both. From 52 on, `sing` with `b.t - 52`, with your moons |
| spit (54) | `knock`, `_beat(b.t, 54, 31)`, looking at the pot (`-b.dir`, because it stands behind her). Your drops leave the pot on 31 and land on 54. The pot: `fx_pot_swell` until 28, `fx_pot_jump` until 31, `fx_pot_spit` until 46, then `fx_pot` |
| boil (82) | `boil`, straight with `b.t`: the arms are up on 72 and the two lanes spout on 82. The pot is `fx_pot_hot` |

Every attack now has its own drawing. The names that begin with `fx_` are objects: the same call, `Kit.Art.boss`, with the place of the object. The point of a thing that stands is the floor under it; the point of a thing that flies is its middle, so it can turn with the transform.

**The pot.** Draw ours in the place of the body of yours, in `_pot` (919), at `at`, with your `z`, rock and swell in the transform. It is 59 px wide and yours is 104, so draw it 1.4 times bigger. `fx_pot` when it is calm; `fx_pot_swell` and then `fx_pot_hot` as the stir gets hotter; `fx_pot_tipped` in the defeat, without your own rock, because it already lies down. The green runs out to the side it looks to.

**What stays by code.** The steam and the shadow of the pot, the puddles, the drops of the spit, the moons, the smoke, the lizard, `_scratch`, and the dust of `_sweep`.

**Care.** In `piece.gd`, `_boss` (652) calls `_body` (723): replace that call. Our `tail` turns round by itself, so take `p.spin` out of the width (line 667), or she becomes a thin strip in the middle of the blow: we tried it and saw it. In `_sweep` keep the dust and take out the three arcs if they no longer follow the tail.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check cuca` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** A second paw that seems to hit where there is no danger. Feet that slide. A back turned to the player that he does not notice.

**What to look at in the film.** The ladle: in the pot in the stir, and never two ladles. The stir: with the sound off, do you see that it is time to run to her? And the claw: paw, scratch and red floor on the same tick.
