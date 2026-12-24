# props_party: the drawings of the party

**Kind** new drawings inside finished pieces. **City** `salvador` and `rio`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`: `drum_circle` first

**The idea.** Drums, pots, trays, a float with its macaw, clay pots and sweets, drawn in the style of the fighters. The first four games exist. `clay_pot` does not: there you can start with these drawings from the first day.

**What is ready.** 38 drawings in `art/props/party/`, transparent around, with the size in game px:

drum 79x86, drum_struck 82x97, hand_drum 52x92, stick_1 31x54, stick_2 38x54, pan 90x33, pan_full 90x37, tray 86x35, tray_full 86x39, big_pot 170x108, okra_tub 220x118, pot_hat 56x33, clay_pot 70x100, clay_pot_cracked 70x100, clay_pot_breaking 110x126, clay_pot_gold 77x104, sweet_1 22x12, sweet_2 22x13, sweet_3 22x13, sweet_4 22x11, sweet_5 22x12, sweet_6 22x13, rope 140x19, rope_bow 154x52, float_deck 420x88, macaw 300x138, feather_fan 180x160, wheel 83x84, lights 130x46, star 78x76, mask 102x88, wheel_half_1 58x84, wheel_half_2 46x84, feather_1 44x56, feather_2 48x50, feather_3 49x44, deck_broken 100x69, confetti 90x76.

**What to do, piece by piece.** One pull request per piece, in this order. The number is the line of the function in `kit/main`.

| piece | function | drawing | care |
|---|---|---|---|
| `drum_circle` | `_drum` (`piece.gd` 321) | `drum`, `drum_struck`, `hand_drum` | The tall one is `hand_drum`. The light on the skin and the rings that run over it tell the player when to hit: keep them by code, on the skin of the drawing. |
| `kitchen` | `_tray` (`piece.gd` 601) | `tray`, `tray_full` | You have three dishes and the drawing has one. Use `tray` and keep your food on top of it. |
| `kitchen` | `_great_pot` (`piece.gd` 802) | `big_pot` | Your point is the underside, like ours. It turns when the pot leans. |
| `kitchen` | `_pan` (`piece.gd` 586) | `pan` | Yours is seen from above and ours from the side. Try it only where the pan stands still; the one that spins in the air stays yours. |
| `carnival_float` | `_float` (`piece.gd` 483) | `float_deck`, `deck_broken` | Your deck is about 500 px wide and ours 420, so make it larger. The mirrors that shine and the fringe that moves stay by code, on top. |
| `carnival_float` | `_piece` (`piece.gd` 547) | `wheel`, `wheel_half_1`, `wheel_half_2`, `feather_1`, `feather_2`, `feather_3` | A wheel is 62 px wide in your game. The cracks that count the hits stay on top. The lamps stay by code; the feathers have three drawings and yours have four colours, so use the tint for one of them. |
| `carnival_float` | `_macaw` (`piece.gd` 602) | `macaw` | One drawing, with open wings. Yours raises its wings before it beats them, and that is the warning. Try it with the whole bird: down and wide, then up. If the blow is harder to read than now, keep your macaw. |
| `rope_pull` | `_tub_front` (`piece.gd` 516) | `okra_tub` | Whoever falls stands inside it: behind him `_tub_back` (`piece.gd` 507), in front of him the wall. Our tub is one drawing, so put it in front, and paint the stew that moves over it. If the diver disappears, keep yours. |
| `rope_pull` | `_pot` (`piece.gd` 568) | `pot_hat` | The pot that ends on a head. The rope stays by code: it bends and trembles, and ours cannot. |
| [`clay_pot`](clay_pot.md) (new) | yours to write | `clay_pot`, `clay_pot_cracked`, `clay_pot_breaking`, `clay_pot_gold`, `sweet_1`, `sweet_2`, `sweet_3`, `sweet_4`, `sweet_5`, `sweet_6` | Follow its own card. First cracked, then breaking, then nothing: three moments, never one. |

**Not used yet:** `rope` and `rope_bow` (still), `stick_1`, `stick_2`, `pan_full`, `feather_fan`, `lights`, `star`, `mask` and `confetti`. Use them where they help, for instance `lights` over the street in `clay_pot`.

**What not to touch.** `tick`, `start`, `bot`, the points, the places, the times, and every size that a rule reads. Make the drawing fit the size that the
piece has now (the last number of `Kit.Art.put`), not the other way round. Keep by code what tells the player something: marks, rings, glows, cracks that count hits,
shadows, dust, things that spin. If a drawing says less than your shape, keep your shape and write one line about it in `NOTES.md`.

**How to prove it.** `bash kit.sh check <id>` GREEN, and the bot scores the same as before the change, to the last point: that shows that no rule moved.
Then `bash kit.sh film <id>`, look at every sheet, and put a new `preview.jpg` that shows the new drawings.

**What cannot happen.** A drum that gives no light when it should be hit. A diver who disappears. A bird that hits without a warning.

**What to look at in the film.** The beat: the drum answers on the same tick as the sound. The float when it loses a wheel: whole, cracked, halves on the floor.
