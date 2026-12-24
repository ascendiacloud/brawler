# boss_art_iara: the drawings of the lady of the water

**Kind** new drawings inside a finished boss. **City** `fortaleza`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`

**The idea.** Your Iara lives in a pool that travels with her, and that idea stays. Now she has a body drawn frame by frame: long dark hair, a green top, a golden fin and a spear made of water.

**What is ready.** `art/bosses/iara/`: 366 frames in 15 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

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
| `song` | 172 | a hand on the chest; the mouth opens and the arm goes out on 55 |
| `whirl` | 121 | both hands turn the spear; it is down in the floor on 52 |
| `dive` | 38 | goes down through the floor line, gone on 37 |
| `rise` | 25 | comes up out of it |
| `stranded` | 150 | lies until 34, then sits on the floor and the tail flaps: 58, 108 and 134 |
| `fx_needle` | 1 | one needle of water; the point is its middle |

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| idle | `idle`; `glide` while the pool travels |
| dive | `dive`, `b.t * 38 / 30`. The drawing already goes down and is already cut at the water line: do not move it. Your foam in front hides the cut |
| rise | `rise`, straight with `b.t` |
| stranded | `fall` for the first 35 ticks: she lands on 35. Then `stranded`, `b.t - 15`: a moment lying, then sitting with the tail flapping, until your dive |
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
| needles (34) | `wave`, `_beat(b.t, 42, 34)`: the spear comes down and the needles leave on that tick. Draw them with `fx_needle`, turned to where each one goes |
| song (54) | `song`, straight with `b.t`: the mouth opens as your first ring becomes dangerous. Your rings stay |
| whirl (46) | `whirl`, `_beat(b.t, 52, 46)`: the spear is in the floor when the whirlpool opens. Your whirlpool stays |

Every attack now has its own drawing. The names that begin with `fx_` are objects: the same call, `Kit.Art.boss`, with the place of the object. The point of a thing that stands is the floor under it; the point of a thing that flies is its middle, so it can turn with the transform.

**What stays by code.** The pool (`_pool`, 235), the foam and the shell (`_foam_and_shell`, 518), the rings of the song, the whirlpool, the drops.

**Care.** In `piece.gd`, `_iara` (263) works out the pose and calls `_body` (428): replace that call. Draw the pool first, then her, then the foam in front, so that she stands in the water and not on it.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check iara` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** A lady who stands on top of the water like a sticker. A wave that runs with its back to where it goes. A weakness that nobody sees.

**What to look at in the film.** The first second when she leaves the pool: does it say "now"? And the edge between the tail and the water in every state.
