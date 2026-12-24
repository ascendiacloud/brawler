# boss_art_mula: the drawings of the headless mule

**Kind** new drawings inside a finished boss. **City** `salvador`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`

**The idea.** Your mule has a fight of speed: she charges, brakes, and gets tired. Now she has a body drawn frame by frame: a black coat, silver hooves, an iron collar with a broken chain, and fire where the head should be.

**What is ready.** `art/bosses/mula/`: 240 frames in 15 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

| move | ticks | what it is |
|---|---|---|
| `walk` | 56, loop | 111 px per turn of the loop |
| `gallop` | 36, loop | 288 px per turn of the loop |
| `brake` | 22 | hooves forward, then standing |
| `idle` | 36, loop | standing, the fire moves |
| `stomp` | 72 | she rears and the hooves land on 40; ends 21 px ahead |
| `breath` | 86 | the neck goes back, the fire leaves on 37 |
| `hurt` | 24 | a blow taken |
| `fall` | 65 | lands on 31 |
| `get_up` | 50 | ends 44 px ahead |
| `dizzy` | 52, loop | legs apart, weak |
| `fx_breath` | 37 | the fire that leaves her; same place and side as the body, from tick 39 of `breath` |
| `kick` | 62 | looks ahead and kicks BACKWARD: both hind hooves go out on 38 |
| `paw` | 48 | a front hoof scratches the ground on 9, 25 and 41: she is going to run |
| `winded` | 52, loop | legs apart, neck down, the fire small like a candle |
| `fx_flame` | 24, loop | a flame on the floor, 25 px wide |

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| idle, proud | `idle` |
| charge, double, after the warning | `gallop`. She runs 11 px per tick and the drawing covers 8 px per tick, so play it faster: `ticks = b.t * 11 / 8` |
| brake | `brake` |
| spin | `stomp` held on tick 30, front legs in the air, while she turns |
| winded | `winded`: this is the moment to hit her, and the small fire says it |
| phase | `hurt`, then `idle` |
| defeat | `fall`, then `get_up` and `walk` for the way out |

**The attacks.** The numbers of `moves()` do not change; the drawing follows them. Up to the end of your warning, play the drawing faster or slower, so that
our blow lands on your first dangerous tick:

```gdscript
func _beat(t: int, hit: int, warn: int) -> int:      # hit: tick of the blow in the drawing. warn: your warning
	return hit * t / warn if t < warn else hit + t - warn
```

| attack | drawing |
|---|---|
| stomp (40) | `stomp`, straight with `b.t`: the blow is on 40 in both |
| breath (42) | `breath`, `_beat(b.t, 37, 42)`, and `fx_breath` from tick 39 of the drawing. The danger is 250 wide: if the fire of the drawing ends before it, add yours (`_blow_fire`, 816) |
| charge (46) | `paw`, `_beat(b.t, 48, 46)`, then `gallop` with `(b.t - 46) * 11 / 8` |
| double (38) | `stomp`, straight with `b.t`: she rears and the hooves come down as the warning ends. Then `gallop` with `(b.t - 38) * 11 / 8` |
| kick (32) | `kick`, `_beat(b.t, 38, 32)`, with `b.dir`: your code already turns her back to the player and puts the danger behind her. The hooves reach about 70 px and the danger goes to 210: paint a gust of dust and sparks from the hooves to the end of the danger |
| trail (30) | `gallop`. The fire on the floor is `fx_flame`, two or three in each place, not all on the same tick; your marks in the stone stay |

Every attack now has its own drawing. The names that begin with `fx_` are objects: the same call, `Kit.Art.boss`, with the place of the object. The point of a thing that stands is the floor under it; the point of a thing that flies is its middle, so it can turn with the transform.

**What stays by code.** Where and when the fire on the floor burns, the ring of the stomp (`_ring`, 843), the dust, the light on the stones.

**Care.** In `piece.gd`, `_mule` (600) paints everything: keep its first part (place, light, shadow, dust) and replace the body. Your fire grows and shrinks with `s.fire`; ours is small only in `winded`, so show the rest with the light on the floor and with sparks. If your last scene shows a real head, keep that part as it is.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check mula` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** Hooves that slide. Fire that leaves her neck a moment late. Two fires on one neck.

**What to look at in the film.** The charge: the hooves and the street at the same speed. The brake and the weak moment after it: it must read as "now".
