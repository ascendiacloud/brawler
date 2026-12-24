# boss_art_boitata: the drawings of the serpent of fire

**Kind** new drawings inside a finished boss. **City** `porto_alegre`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`

**The idea.** The most difficult of the six, so leave it for the end. Your serpent is a chain of 44 joints that follows the path of its head, and it can go anywhere. Ours is drawn frame by frame: blue scales, a mane of fire, seen from the side. You choose where each one is better.

**What is ready.** `art/bosses/boitata/`: 152 frames in 13 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

| move | ticks | what it is |
|---|---|---|
| `slither` | 29, loop | 178 px per turn of the loop |
| `coil` | 56 | from moving to rolled up |
| `idle` | 72, loop | rolled up, head high |
| `lunge` | 57 | leaves on 38, bites on 50; about 583 px long at the end |
| `stuck` | 34 | stretched on the floor, tongue out |
| `recover` | 16 | pulls itself back |
| `embers` | 89 | the head goes up and spits on 38 |
| `hurt` | 39 | a blow taken |
| `get_up` | 36 | from the floor to rolled up |
| `dizzy` | 70, loop | rolled up, tongue out |
| `fall` | 32 | lands on 23 |
| `fx_ember` | 12, loop | the ball of fire in the air; the point is its middle |
| `fx_ember_floor` | 34 | the fire where it lands |

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| moving along the street | `slither` |
| stopping | `coil`, then `idle` |
| stun | `stuck` after the lunge, then `recover`; after any other attack `dizzy` |
| phase | `hurt`, then `idle` |
| defeat | `fall`, then your ending |

**The attacks.** The numbers of `moves()` do not change; the drawing follows them. Up to the end of your warning, play the drawing faster or slower, so that
our blow lands on your first dangerous tick:

```gdscript
func _beat(t: int, hit: int, warn: int) -> int:      # hit: tick of the blow in the drawing. warn: your warning
	return hit * t / warn if t < warn else hit + t - warn
```

| attack | drawing |
|---|---|
| lunge (42) | `lunge`: up to tick 42 `_beat(b.t, 38, 42)`, then `38 + (b.t - 42) * 12 / 28`, so that the head travels with your danger. The drawing stretches from where the body is rolled up: give that point, not the head. It reaches 366 px and your danger about 410, so make it 1.12 times wider with the transform |
| embers (54) | `embers`, `_beat(b.t, 38, 54)`, with `fx_ember` in the air and `fx_ember_floor` where it lands |
| glare (46) | for now `embers` held on tick 24, head high, with your beam |
| sweep (44), ring (64), eight (46) | your joints, as now: the body goes up and down the street, and a drawing from the side cannot. Give them the colours of ours: blue scales, orange belly, fire on the back |

Where we have no drawing of our own yet, the table says which pose to use for now. When the real one arrives, only that name changes. Write those attacks in `NOTES.md`.

**What stays by code.** The joints in the three attacks above, the beam, the pillars, the fireflies, the light on the floor.

**Care.** In `piece.gd`, `_body` (536) paints the joints and `_head` (611) the head; `_strike` (740) the danger. The change between the two bodies must happen where nobody sees it: when it is rolled up, inside a burst of fire, never in the middle of a movement. **First do only `idle`, `embers` and `hurt`, film them, and look.** If the two bodies look like two different animals, stop there, open the pull request as a draft and say so.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check boitata` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** Two serpents at the same time. A body that jumps from one place to another. A danger that the drawing does not touch.

**What to look at in the film.** The change from one body to the other, frame by frame, with `closeup`. Then the lunge: the teeth on the red floor on the same tick.
