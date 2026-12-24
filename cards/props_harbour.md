# props_harbour: the drawings of the harbour

**Kind** new drawings inside finished pieces. **City** `santos`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`: `conveyor` first

**The idea.** Your harbour games have good rules. Now crates, sacks, containers and the pelican are drawn in the style of the fighters. Take out the shape made by code, put the drawing in the same place, and leave the game as it is.

**What is ready.** 20 drawings in `art/props/harbour/`, transparent around, with the size in game px:

crate 70x70, crate_cracked 70x70, crate_split 70x70, crate_open 70x70, crate_gold 70x70, crate_gold_cracked 70x70, crate_fish 74x67, crate_target 70x70, coffee_sack 67x66, coffee_sack_torn 81x66, plank_1 68x32, plank_2 42x23, plank_3 45x22, pelican 77x74, container_blue 180x84, container_red 180x83, spreader 180x131, belt 290x81, belt_middle 113x81, crane 418x250.

**What to do, piece by piece.** One pull request per piece, in this order. The number is the line of the function in `kit/main`.

| piece | function | drawing | care |
|---|---|---|---|
| `conveyor` | `crate` (`look.gd` 124) | `crate_target`; `crate_split` when it has cracks | The metal strap is not in the drawing: keep yours on top. When it cracks, the red mark must stay visible: draw it by code over `crate_split`. Your crate is 62 wide and the drawing 70, so the scale is `size / 70`. |
| `conveyor` | `sack` (`look.gd` 160), `_piled` (`look.gd` 235) | `coffee_sack`, `coffee_sack_torn` | A sack that lands still has to squash. The lean of `wob` can be a skew in the transform. |
| `conveyor` | `belt` (`look.gd` 33) | `belt` | The drawing stands still. Paint the moving rubber and the turning rollers over it by code, or the belt looks broken. |
| `conveyor` | `pallet` (`look.gd` 212) | `spreader` | Only the hook that takes the pallet away. The pallet stays by code. |
| `conveyor` | `bit` (`look.gd` 356), kind plank | `plank_1`, `plank_2`, `plank_3` | They fade and turn as now. |
| `crane_stack` | `_box` (`piece.gd` 439) | `container_blue`, `container_red` | Your boxes are 92x27 in six colours and gold; we have two colours, 180x84. The low shape is part of the game, so do not make it taller. Try the drawing squeezed for these two colours. If they look strange beside the other four, keep all of them by code. |
| `crane_stack` | `_jib` (`piece.gd` 521) | `spreader` | Only the part that holds the box, made small. The locks that light up stay by code. |
| `crane_stack` | `_pelican` (`piece.gd` 623) | `pelican` | Only while it sits. There is no drawing of it flying, so your flying one must get the same colours and the same size, or it changes into another bird. |

**Not used yet:** the other crates (`crate_gold`, `crate_fish`, `crate_open` and more), `crane` and `belt_middle`. They are for new pieces.

**What not to touch.** `tick`, `start`, `bot`, the points, the places, the times, and every size that a rule reads. Make the drawing fit the size that the
piece has now (the last number of `Kit.Art.put`), not the other way round. Keep by code what tells the player something: marks, rings, glows, cracks that count hits,
shadows, dust, things that spin. If a drawing says less than your shape, keep your shape and write one line about it in `NOTES.md`.

**How to prove it.** `bash kit.sh check <id>` GREEN, and the bot scores the same as before the change, to the last point: that shows that no rule moved.
Then `bash kit.sh film <id>`, look at every sheet, and put a new `preview.jpg` that shows the new drawings.

**What cannot happen.** A box that changes size and lands in another place. A belt that stands still. A crate to break that looks like a crate to leave.

**What to look at in the film.** The moment when a crate breaks: whole, split, planks, with no jump between them. Then the full belt: can you still tell at a glance what to hit?
