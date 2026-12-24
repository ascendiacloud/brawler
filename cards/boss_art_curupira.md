# boss_art_curupira: the drawings of the keeper of the forest

**Kind** new drawings inside a finished boss. **City** `curitiba`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** on the branch of your open pull request #26, after `git fetch kit` and `git merge kit/main` (the drawings live there), after the cover is fixed

**The idea.** Your Curupira hides, runs backward and wakes the forest. Now he has a body drawn frame by frame: hair of fire, clothes of leaves, feet turned backward, a clean face and no spear. With this drawing, the change of the face that [repairs](repairs.md) asks for is no longer needed.

**What is ready.** `art/bosses/curupira/`: 166 frames in 20 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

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
| `root` | 108 | both hands on the ground, pushes on 39; stands up from tick 84 on |
| `whistle` | 140 | fingers to the mouth, whistles from 16, the arm points on 56 |
| `wake` | 124 | arms crossed, then thrown open on 26, the hair doubled |
| `fx_jay`, `fx_jay_dive`, `fx_jay_landed` | 20, loop; 1; 1 | the blue jay: flying, diving, standing. Flying and diving, the point is its middle |
| `fx_root` | 8 | the root comes out of the ground and stays |
| `fx_root_small` | 1 | a small one, for the trail |
| `fx_bush` | 1 | the bush he hides in, 90 px wide |
| `fx_nut`, `fx_cone` | 1 each | a pine nut and a cone; the point is the middle |

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| idle | `idle` |
| hop, vault | `walk`, with your height in the place you give. Your trail of footprints stays |
| trail, vanish | `walk`, fading with the alpha of the tint |
| flat | `fall`, `_beat(b.t, 40, 22)`: he lands on your 22. It holds its last frame: rock it slowly, about 3 degrees to each side, and keep your embers. `get_up` for the last 20 ticks, three ticks for each of yours. The fall is inside the drawing: take your `b.z` and your turn (`p.rot`) out of the picture |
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
| root (38) | `root`, `_beat(b.t, 39, 38)`; from your tick 48 on, `84 + b.t - 48`, so that he stands up before the state ends. Each root of the trail is `fx_root`, on its own ticks, looking where the attack goes; use `fx_root_small` between them |
| ambush (46) | only `fx_bush` until 46, trembling a little more each tick; your two eyes in the leaves stay. He comes out on 46 with `low_sweep` on tick 41, the leg stretched along the floor. Hold that tick while he slides, until 124, then let the move end |
| nuts (50) | `swipe`, `_beat(b.t, 34, 24)`: your nuts leave him on 25 and land on 50, so the hand must be in front on 24. Draw them with `fx_nut`, turning; one `fx_cone` among them is welcome |
| birds (56) | `whistle`, straight with `b.t`: the arm points on 56, when the birds arrive. `fx_jay` while they turn in the sky, `fx_jay_dive` for the last 14 ticks of the warning, `fx_jay` again when they leave |
| wake (62) | `wake`, straight with `b.t`, until 84: the arms are open when the first roots come out on 62. Then `whistle`, `b.t - 84`, because your code calls the birds on 100. The roots are `fx_root` |

Every attack now has its own drawing. The names that begin with `fx_` are objects: the same call, `Kit.Art.boss`, with the place of the object. The point of a thing that stands is the floor under it; the point of a thing that flies is its middle, so it can turn with the transform.

**What stays by code.** Where and when every root, nut and bird goes, the sprouts, the cracks and pebbles, the leaves, the footprints, the dust.

**Care.** In `piece.gd`, `_boss` (646) calls `_body` (749), and that calls `_face` (822) and `_spear` (808): replace the first call and the rest goes with it. The backward feet are already in the drawing: do not turn them again.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check curupira` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** Paint on his face or body. A spear that floats. A blow that reaches farther than anything you can see.

**What to look at in the film.** The hand and the gust: is it clear how far the danger goes? And the footprints: they must still point the wrong way.
