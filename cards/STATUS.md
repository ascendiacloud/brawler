# What is open

## December 24: more than a hundred pull requests

The first set is finished, all of it. The second set arrives faster than we can test it. Every line is read, every piece is tested and every film is looked at before it is merged, so there is a queue; nothing is forgotten.

- **Merged:** the 42 of the first set, the first round of repairs (`tram` is in the queue), the bosses `curupira` and `saci` with their new drawings, and the new drawings of `cuca`, `capybaras`, `snow_day`, `pine_nuts`, `carnival_float`, `drum_circle`,
  `kitchen`, `kite_duel`, `beach_penalty`, `coconuts`, `conveyor`, `crane_stack` and `arm_wrestling`. Three weathers: `weather_fortaleza_moon`, `weather_salvador_lanterns`, `weather_rio_rain`.
- **Read, in the test queue:** `boto`, `mapinguari`, `lobisomem`, `boi_bumba`, `clay_pot`, `fish_market`, `laundry`, `tapioca_flip`, `marbles`, `mechanical_bull`, `iara`, `mula`, `rope_pull`, `footvolley`, `crab_race`, `tram`,
  `weather_santos_fog`, `weather_porto_alegre_wind`, `weather_curitiba_frost`. Please do not push to these branches now: a new commit sends the piece back to the end of the queue.

## Start here, in this order

**1. The most wanted: party games for three and four friends.** [party_four](party_four.md), twelve games, and the twelve new ones in section 9. Nobody has sent one yet, and they are what our friends will play first.

**2. Small repairs, third round:** [repairs_3](repairs_3.md). What we found while reading and watching what you sent today. The first round ([repairs](repairs.md)) is done.
**One pull request to join again:** `carnival_float` (#62) now collides with two others of yours that are merged. The page says how.

**3. New drawings for your games.** We drew the objects and the bosses in the style of the fighters. The rules are yours and stay; only the picture changes. Read "The shared drawings" in [AGENTS.md](../AGENTS.md) first.

**New on December 24:** the attacks that had no drawing now have one. Cuca, Curupira, Saci, Iara and Mula got 43 new moves and objects (the pot, the jays, the roots, the bush, the flame), and their cards say which one goes with each attack. If you already began one of them, run `git fetch kit` and `git merge kit/main` and read its table again: the old names did not change.

| card | where the drawings go |
|---|---|
| [props_beach](props_beach.md) | `coconuts`, `beach_penalty`, `footvolley`, `kite_duel`, `crab_race`, `arm_wrestling` |
| [props_south](props_south.md) | `pine_nuts`, `snow_day`, `capybaras`, `tram`, `arm_wrestling` |
| [props_party](props_party.md) | `drum_circle`, `kitchen`, `carnival_float`, `rope_pull`, and the new `clay_pot` |
| [boss_art_iara](boss_art_iara.md) | `iara` |
| [boss_art_mula](boss_art_mula.md) | `mula` |
| [boss_art_boitata](boss_art_boitata.md) | `boitata`, the hardest: leave it for the end |

**Still to do in the drawings:** `art_drifter` has 4 of its 36 moves done. If the other 32 need nothing, say so in a pull request; if they do, they are yours.

**4. The second set: 18 pieces.** What is already merged or in the queue is in the list at the top. They follow [AGENTS.md](../AGENTS.md), like the others. One row is one round of three.

| boss | bonus stage | party game for two |
|---|---|---|
| [boto](boto.md) | [clay_pot](clay_pot.md) | [tapioca_flip](tapioca_flip.md) |
| [lobisomem](lobisomem.md) | [bonfire_jump](bonfire_jump.md) | [dance_off](dance_off.md) |
| [mapinguari](mapinguari.md) | [fish_market](fish_market.md) | [marbles](marbles.md) |
| [boi_bumba](boi_bumba.md) | [laundry](laundry.md) | [mechanical_bull](mechanical_bull.md) |
| [matinta](matinta.md) | [roof_leaks](roof_leaks.md) | [hammock_war](hammock_war.md) |
| [loira](loira.md) | [cheese_wheels](cheese_wheels.md) | [sack_race](sack_race.md) |

**5. Weathers, a second one for each city: all six arrived.** The first ones stay. These are other days in the same street.

| card | city |
|---|---|
| [weather_fortaleza_moon](weather_fortaleza_moon.md): full moon | Fortaleza |
| [weather_salvador_lanterns](weather_salvador_lanterns.md): the night of the lanterns | Salvador |
| [weather_rio_rain](weather_rio_rain.md): summer rain | Rio |
| [weather_santos_fog](weather_santos_fog.md): fog in the harbour | Santos |
| [weather_porto_alegre_wind](weather_porto_alegre_wind.md): the cold south wind | Porto Alegre |
| [weather_curitiba_frost](weather_curitiba_frost.md): frost | Curitiba |

**6. Second pass:** [second_pass](second_pass.md). After the repairs and the new drawings: watch all 28 games, bosses and weathers, give marks, and make the five weakest better. One piece, one pull request.

**7. Six new bonus stages**, for one or two players.

| card | city |
|---|---|
| [brick_wall](brick_wall.md): the old wall | Curitiba |
| [popcorn_cart](popcorn_cart.md): the popcorn cart | Rio |
| [cane_press](cane_press.md): the sugar cane press | Santos |
| [sand_castle](sand_castle.md): the castle and the tide | Fortaleza |
| [book_towers](book_towers.md): the book fair | Porto Alegre |
| [giant_cake](giant_cake.md): the giant cake | Salvador |

**8. Party games for three and four friends, the most wanted of all:** [party_four](party_four.md). The kit now takes up to four players. Twelve games, one small pull request each, with a table that says how each one is played with three and with four. `git fetch kit` first: `check`, `film` and the example `pieces/_example_party` are new.

**9. Twelve new party games, for 2, 3 and 4 friends.** All of them follow the example `pieces/_example_party`. Begin with the one that makes you laugh.

| card | city |
|---|---|
| [hot_coconut](hot_coconut.md): the hissing coconut | Fortaleza |
| [frescobol](frescobol.md): do not drop it | Rio |
| [statues](statues.md): statues | Salvador |
| [tube_chairs](tube_chairs.md): the last seat | Curitiba |
| [paper_boats](paper_boats.md): paper boats | Porto Alegre |
| [bumper_cars](bumper_cars.md): bumper cars | Porto Alegre |
| [runaway_chicken](runaway_chicken.md): the runaway chicken | Salvador |
| [stilts](stilts.md): on stilts | Rio |
| [photo_booth](photo_booth.md): the photo booth | Curitiba |
| [fishing_stall](fishing_stall.md): the fishing stall | Fortaleza |
| [domino_slam](domino_slam.md): the domino table | Santos |
| [foosball](foosball.md): table football | Santos |

`git fetch kit` before each round.

---

## Streets to repair

The backgrounds of the cities still to do, with their own guide and proof: [CITY.md](../CITY.md). The seams come first: every player crosses them.

| card | what |
|---|---|
| [city_salvador](city_salvador.md) | Salvador: 3 panels |
| [city_rio](city_rio.md) | Rio: 3 panels |
| [city_porto_alegre](city_porto_alegre.md) | Porto Alegre: 3 panels |

## When everything is taken

1. Choose the weakest piece you made, film it again next to your best one, and bring it to the same level.
2. An idea of your own: [_blank.md](_blank.md).
