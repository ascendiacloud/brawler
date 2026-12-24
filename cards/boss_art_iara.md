# boss_art_iara: the drawings of the lady of the water

**Kind** new drawings inside a finished boss. **City** `fortaleza`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`

**The idea.** Your Iara lives in a pool that travels with her, and that idea stays. Now she has a body drawn frame by frame: long dark hair, a green top, a golden fin and a spear made of water.

**What is ready.** `art/bosses/iara/`: 205 frames in 9 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

| move | ticks | what it is |
|---|---|---|
| `glide` | 60, loop | moving, 4.1 px per tick |
| `idle` | 60, loop | standing on her tail |
| `wave` | 93 | the spear goes up and strikes; the wave leaves on 42 |
| `tail` | 84 | the tail lands on 46 |
| `hurt` | 39 | a blow taken |
| `fall` | 85 | lands on 35; the body ends 86 px behind |
| `get_up` | 47 | ends 47 px behind the place where the fall began |
| `dizzy` | 82, loop | leaning on the spear |
| `fx_wave` | 30, loop | the wave itself, on the floor |

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| idle | `idle`; `glide` while the pool travels |
| dive, rise | `idle`, going down into and up out of the pool. Hide what is under the water with your foam in front of her |
| stranded | `fall`, lying there while she is out of the water, then `get_up`. If that is too short for the time she is weak, stay on the last frame of the fall |
| phase | `hurt`, then `idle` |
| tide | `wave` |
| defeat | `fall` |

**The attacks.** The numbers of `moves()` do not change; the drawing follows them. Up to the end of your warning, play the drawing faster or slower, so that
our blow lands on your first dangerous tick:

```gdscript
func _beat(t: int, hit: int, warn: int) -> int:      # hit: tick of the blow in the drawing. warn: your warning
	return hit * t / warn if t < warn else hit + t - warn
```

| attack | drawing |
|---|---|
| tail (34) | `tail`, `_beat(b.t, 46, 34)` |
| wave (46) | `wave`, `_beat(b.t, 42, 46)`, and `fx_wave` for the wave that runs on the floor, on its own ticks, looking where it goes |
| needles (34) | for now `wave`, `_beat(b.t, 42, 34)`: the spear comes down and your needles leave |
| song (54) | for now `idle`, higher out of the water, with your rings of sound |
| whirl (46) | for now `tail`, `_beat(b.t, 46, 46)`, with your whirlpool |

Where we have no drawing of our own yet, the table says which pose to use for now. When the real one arrives, only that name changes. Write those attacks in `NOTES.md`.

**What stays by code.** The pool (`_pool`, 235), the foam and the shell (`_foam_and_shell`, 518), the needles, the rings of the song, the whirlpool, the drops.

**Care.** In `piece.gd`, `_iara` (263) works out the pose and calls `_body` (428): replace that call. Draw the pool first, then her, then the foam in front, so that she stands in the water and not on it.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check iara` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** A lady who stands on top of the water like a sticker. A wave that runs with its back to where it goes. A weakness that nobody sees.

**What to look at in the film.** The first second when she leaves the pool: does it say "now"? And the edge between the tail and the water in every state.
