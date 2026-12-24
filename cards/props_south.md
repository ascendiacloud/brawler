# props_south: the drawings of the south

**Kind** new drawings inside finished pieces. **City** `curitiba` and `porto_alegre`. **Guide** [AGENTS.md](../AGENTS.md), "The shared drawings". **Start** `git fetch kit`, then a branch from `kit/main`: `pine_nuts` first

**The idea.** Pine cones, snow, capybaras, geese and the things that people send down a hill, drawn in the style of the fighters, for the four games of the south and the arm wrestling.

**What is ready.** 29 drawings in `art/props/south/`, transparent around, with the size in game px:

pine_nut 21x26, pine_nut_heap 70x37, cone 84x96, cone_swollen 92x100, cone_bursting 112x100, basket 70x74, basket_full 72x74, jay 66x51, jay_flying 74x62, snowball 25x24, snowball_big 61x60, snowman 127x130, bench_snow 160x98, snow_burst 78x70, capybara 130x79, capybara_sitting 89x80, capybara_pup 66x46, goose 79x86, goose_angry 136x100, bicycle 170x99, tram_front 219x330, barrel 68x90, barrel_broken 92x68, sofa 180x111, orange_cart 160x123, suitcase 70x59, tyres 116x83, orange 21x22, bell 31x44.

**What to do, piece by piece.** One pull request per piece, in this order. The number is the line of the function in `kit/main`.

| piece | function | drawing | care |
|---|---|---|---|
| `pine_nuts` | `_cone` (`piece.gd` 515) | `cone`, `cone_swollen`, `cone_bursting` | The three drawings are your warning before it bursts. Change them on the same ticks where your cone changes now. |
| `pine_nuts` | `_seed` (`piece.gd` 558), `_heap` (`piece.gd` 574) | `pine_nut`, `pine_nut_heap` | The heap still grows with the number of seeds: change its size. |
| `pine_nuts` | `_basket` (`piece.gd` 589) | `basket`, `basket_full` | Your point is the rim and the basket hangs below it. Ours is the bottom: add the height of the drawing. |
| `pine_nuts` | `_jay` (`piece.gd` 654) | `jay`, `jay_flying` | Only one drawing of it flying. Keep the beat of the wings with a small squash. |
| `snow_day` | `_snowball` (`piece.gd` 337) | `snowball` | It is very small: check that it can be seen against the snow, and keep your trail. |
| `snow_day` | `_cover` (`piece.gd` 440) | `snowman`, `bench_snow`, `snow_burst` | The cover wears out, and the player must see how much is left. With one drawing, show it with your cracks and with its height. |
| `snow_day` | `_giant` (`piece.gd` 565) | `snowball_big` | Turn it as it rolls. If it looks soft when it is large, keep yours. |
| `capybaras` | `_capybara` (`piece.gd` 510) | `capybara`, `capybara_sitting`, `capybara_pup` | One drawing, and your animal walks with its legs. Use `capybara_sitting` wherever it is still. For the walk, try a small step up and down; if it slides, keep your walk and give it the colours of the drawing. |
| `capybaras` | `_goose` (`piece.gd` 788) | `goose`, `goose_angry` | The angry one is the warning. It must come on the same tick as now. |
| `capybaras` | `_bike` (`piece.gd` 757) | `bicycle` | The wheels must turn: your spokes on top. |
| `tram` | `barrel` (`paint.gd` 114), `cart` (`paint.gd` 162), `sofa` (`paint.gd` 214) | `barrel`, `barrel_broken`, `orange_cart`, `sofa` | Fit them to the width that the rule uses now. The tyre, the fridge, the piano and the tram stay by code: our tyres are a heap of three and our tram is seen from the front. |
| `tram` | `_orange` (`paint.gd` 155) | `orange` | They roll: turn them. |
| `arm_wrestling` | `_barrel` (`piece.gd` 567) | `barrel` | It is the table, so its top must stay at the height of the elbows. |

**Not used yet:** `capybara` swimming does not exist, so `_swimmer` stays. `tram_front`, `suitcase`, `tyres` and `bell` are for new pieces.

**What not to touch.** `tick`, `start`, `bot`, the points, the places, the times, and every size that a rule reads. Make the drawing fit the size that the
piece has now (the last number of `Kit.Art.put`), not the other way round. Keep by code what tells the player something: marks, rings, glows, cracks that count hits,
shadows, dust, things that spin. If a drawing says less than your shape, keep your shape and write one line about it in `NOTES.md`.

**How to prove it.** `bash kit.sh check <id>` GREEN, and the bot scores the same as before the change, to the last point: that shows that no rule moved.
Then `bash kit.sh film <id>`, look at every sheet, and put a new `preview.jpg` that shows the new drawings.

**What cannot happen.** An animal that slides without a step. A warning that comes earlier or later than before. White on white.

**What to look at in the film.** The cone before it bursts and the goose before it attacks: with the sound off, would you know in time?
