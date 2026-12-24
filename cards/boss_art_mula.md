# boss_art_mula: the drawings of the headless mule

**Kind** new drawings inside a finished boss. **City** `salvador`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`

**The idea.** Your mule has a fight of speed: she charges, brakes, and gets tired. Now she has a body drawn frame by frame: a black coat, silver hooves, an iron collar with a broken chain, and fire where the head should be.

**What is ready.** `art/bosses/mula/`: 174 frames in 11 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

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

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| idle, proud | `idle` |
| charge, double | `gallop`. She runs 11 px per tick and the drawing covers 8 px per tick, so play it faster: `ticks = b.t * 11 / 8` |
| brake | `brake` |
| spin | `stomp` held on tick 30, front legs in the air, while she turns |
| winded | `dizzy`: this is the moment to hit her |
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
| charge (46), double (38) | for the warning, for now `stomp` up to tick 30, slowly: she rears. Then `gallop` |
| kick (32) | she kicks backward and we have no drawing of it. For now keep your body for this attack; if the two do not fit together, use `stomp`, `_beat(b.t, 40, 32)`, looking to the side of the danger |
| trail (30) | `gallop`, with your fire on the floor |

Where we have no drawing of our own yet, the table says which pose to use for now. When the real one arrives, only that name changes. Write those attacks in `NOTES.md`.

**What stays by code.** The fire on the floor, the ring of the stomp (`_ring`, 843), the dust, the light on the stones.

**Care.** In `piece.gd`, `_mule` (600) paints everything: keep its first part (place, light, shadow, dust) and replace the body. Your fire grows and shrinks with `s.fire`; ours is always the same, so show it with the light on the floor and with sparks. If your last scene shows a real head, keep that part as it is.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check mula` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** Hooves that slide. Fire that leaves her neck a moment late. Two fires on one neck.

**What to look at in the film.** The charge: the hooves and the street at the same speed. The brake and the weak moment after it: it must read as "now".
