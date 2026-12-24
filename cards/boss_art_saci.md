# boss_art_saci: the drawings of the trickster with one leg

**Kind** new drawings inside a finished boss. **City** `rio`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** on the branch of your open pull request #33, after `git fetch kit` and `git merge kit/main` (the drawings live there)

**The idea.** Your Saci is the cleverest one in the street. Now he has a body and a face drawn frame by frame, with both eyes always in sight. This card takes the place of the new face that the board asks for: with these drawings you do not need to paint it.

**What is ready.** `art/bosses/saci/`: 289 frames in 9 moves. The time of each frame is in `list.json`; `Kit.Art.boss` follows it.

| move | ticks | what it is |
|---|---|---|
| `hop` | 39, loop | 135 px per hop. He moves forward only in ticks 0 to 16; from 17 to 38 he stands |
| `idle` | 54, loop | standing on his leg |
| `spin_kick` | 73 | the leg lands on 42, he lands on 59; ends 55 px ahead |
| `cap_throw` | 115 | the cap leaves on 34 and is back on 86; in between, his head is bare |
| `hurt` | 35 | a blow taken; ends 22 px behind |
| `dizzy` | 30, loop | bent and weak |
| `fall` | 55 | lands on 36 |
| `get_up` | 50 | ends 26 px behind the place where the fall began |
| `fx_cap` | 1 | the cap alone; the point is its middle, so turn it with the transform |

**What to do.** Change only what paints the body. The states, the places, `strike`, the life and the weakness stay as they are.

| your state | drawing |
|---|---|
| idle, taunt | `idle` |
| hop | `hop`. The jump is inside the drawing: do not add your own height. Your x may go on as now if the foot does not slide on the floor |
| bare | `cap_throw` held on tick 50: bare head, looking for his cap. There is no drawing of him running without the cap, so give the held one a small jump |
| wear | `cap_throw` from tick 86 |
| vanish, pop, ride | `idle`, fading with the alpha of the tint, inside your dust |
| dizzy | `dizzy` |
| phase | `hurt`, then `idle` |
| defeat | `fall`, lying there until your bottle comes; when it drinks him, make the drawing smaller with the transform |

**The attacks.** The numbers of `moves()` do not change; the drawing follows them. Up to the end of your warning, play the drawing faster or slower, so that
our blow lands on your first dangerous tick:

```gdscript
func _beat(t: int, hit: int, warn: int) -> int:      # hit: tick of the blow in the drawing. warn: your warning
	return hit * t / warn if t < warn else hit + t - warn
```

| attack | drawing |
|---|---|
| kick (30) | `spin_kick`, `_beat(b.t, 42, 30)`. The drawing goes 55 px ahead by itself: if your state also moves him, take one of the two out of the drawing, never out of the rule |
| cap (34) | `cap_throw`, straight with `b.t`: it leaves on 34 in both. Hold tick 50 until your cap comes back, then go on from tick 86. The flying cap is `fx_cap` |
| whirl (42), fake (46) | for now `idle` inside your dust devil |
| smoke (40) | for now `idle`. The small pipe in his hand stays unlit: change the picture of your smoke to dust and dry leaves blown from his open hand. Same place, same size, same ticks |
| storm (54) | for now `cap_throw` held on tick 0, the hand on the cap, with your dust devils |

Where we have no drawing of our own yet, the table says which pose to use for now. When the real one arrives, only that name changes. Write those attacks in `NOTES.md`.

**What stays by code.** The dust devils, the blown dust, the leaves, the bottle and everything that is a trick of his.

**Care.** In `piece.gd`, `_saci` (570) works out the pose and `_figure` (774) paints it, with `_face` (825): replace the call of `_figure`. During the kick your code makes him thin to show the turn (647 and 648): take that out, our drawing already turns. The two must agree in everything about the cap: when `s` says that he has lost it, no drawing with the cap.
Your turn from one side to the other works like this: take the width with `draw_set_transform(at, 0.0, Vector2(absf(face), 1.0))`, draw at `Vector2.ZERO`,
and give the side as `1 if face > 0.0 else -1`. The white flash of a hit is the tint `Color(3, 3, 3)`.

**How to prove it.** `bash kit.sh check saci` GREEN, and the simple bot wins the same number of fights as before the change: that shows that no rule moved. Film it with one and with two players, look at every
sheet, and make one `closeup` for each attack: the picture of the blow and the first dangerous tick must be together. New `preview.jpg`. One pull request.

**What cannot happen.** Any face painted over ours. Two caps at the same time. A jump added to a jump.

**What to look at in the film.** The cap: on the head, in the hand, in the air, back on the head, never two and never none. And the foot on the floor while he stands.
