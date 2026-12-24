# boss_art_curupira: the drawings of the keeper of the forest

**Kind** new drawings inside a finished boss. **City** `curitiba`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** on the branch of your open pull request #26, after `git fetch kit` and `git merge kit/main` (the drawings live there), after the cover is fixed

**The idea.** Your Curupira hides, runs backward and wakes the forest. Now he has a body drawn frame by frame: hair of fire, clothes of leaves, feet turned backward, a clean face and no spear. With this drawing, the change of the face that [repairs](repairs.md) asks for is no longer needed.

**What is ready.** `art/bosses/curupira/`: 143 frames in 9 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

| move | ticks | what it is |
|---|---|---|
| `walk` | 64, loop | 156 px per turn of the loop |
| `stop` | 16 | from the walk to standing |
| `idle` | 65, loop | standing, fists up |
| `swipe` | 68 | open hand: lands on 34, the other on 52 |
| `low_sweep` | 74 | the leg sweeps the floor on 41 |
| `hurt` | 36 | a blow taken |
| `dizzy` | 32, loop | arms down, weak |
| `fall` | 65 | lands on 40 |
| `get_up` | 62 | ends 33 px behind the place where the fall began |

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| idle | `idle` |
| hop, vault | `walk`, with your height in the place you give. Your trail of footprints stays |
| trail, vanish | `walk`, fading with the alpha of the tint |
| flat | `fall`, lying there; `dizzy` for the last part, before he stands |
| phase | `hurt`, then `idle` |
| defeat | `fall` |

**The attacks.** The numbers of `moves()` do not change; the drawing follows them. Up to the end of your warning, play the drawing faster or slower, so that
our blow lands on your first dangerous tick:

```gdscript
func _beat(t: int, hit: int, warn: int) -> int:      # hit: tick of the blow in the drawing. warn: your warning
	return hit * t / warn if t < warn else hit + t - warn
```

| attack | drawing |
|---|---|
| spear (32) | `swipe`, `_beat(b.t, 34, 32)`. He has no spear in the drawing, so `_spear` (808) goes away. The danger stays 230 wide and the hand reaches about 114 px: let the drawing slide forward during the blow, and paint a gust of leaves from the hand to the end of the danger |
| root (38) | `low_sweep`, `_beat(b.t, 41, 38)`, with your root |
| ambush (46) | for now `swipe`, `_beat(b.t, 34, 46)`, when he comes out |
| nuts (50) | for now `swipe`, `_beat(b.t, 34, 50)`: the arm goes back and throws |
| birds (56) | for now `idle`, leaning back with the transform, with your birds |
| wake (62) | for now `low_sweep` held on tick 0, both hands on the ground, until the warning ends; then `idle` |

Where we have no drawing of our own yet, the table says which pose to use for now. When the real one arrives, only that name changes. Write those attacks in `NOTES.md`.

**What stays by code.** Roots, nuts, birds, leaves, footprints, dust.

**Care.** In `piece.gd`, `_boss` (646) calls `_body` (749), and that calls `_face` (822) and `_spear` (808): replace the first call and the rest goes with it. The backward feet are already in the drawing: do not turn them again.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check curupira` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** Paint on his face or body. A spear that floats. A blow that reaches farther than anything you can see.

**What to look at in the film.** The hand and the gust: is it clear how far the danger goes? And the footprints: they must still point the wrong way.
