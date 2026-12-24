# What is open

## December 24: the first set is finished, thank you

Forty-two pull requests arrived. Every line was read, and each piece is tested before it is merged.

- **Merged today, 40:** `drum_circle`, `footvolley`, `cuca`, `conveyor`, `pine_nuts`, `mula`, `tram`, `kite_duel`, `beach_penalty`, `city_curitiba`, `coconuts`, `weather_porto_alegre`, `weather_salvador`, `art_boxer`, `weather_fortaleza`, `soapbox_race`, `weather_curitiba`, `art_valet`, `crane_stack`, `crab_race`, `arm_wrestling`, `art_capoeira`, `boitata`, `snow_day`, `art_ice_cream`, `weather_rio`, `rope_pull`, `art_grappler`, `weather_santos`, `art_grill`, `art_heavyweight`, `kitchen`, `carnival_float`, `capybaras`, `art_drifter`, `art_gentleman`, `art_rancher`, `art_rocker`, `art_courier`, `art_bouncer`.
- **Merged before:** the nine street rivals (`rig_valet`, `rig_courier`, `rig_bouncer`, `rig_ice_cream`, `rig_grill`, `rig_docker`, `rig_bodybuilder`, `rig_granny`, `rig_skater`),
  `city_fortaleza`, `city_santos`, the boss `iara` and the party game `barbecue`.

## Start here, in this order

**1. The two pull requests that stayed open.** Same branch, after `git fetch kit` and `git merge kit/main`: the new drawings live there. We drew both, and that also solves the face.

- **`curupira` (#26):** first the cover: `preview.jpg` has 628,952 bytes and the check allows 600 KB. Then the new body, with a clean face: [boss_art_curupira](boss_art_curupira.md).
- **`saci` (#33):** the new face and body, ready to use: [boss_art_saci](boss_art_saci.md). In the old one the cap covers the eyes and the mouth is a white band. Old cartoons mocked Black
  people with exactly that picture. It is surely not what you meant, but a player may see it at first glance. In the new one he is the cleverest one in the street, and looks it.

**2. Small repairs:** [repairs](repairs.md). One wrong line here and there in pieces that already work, with file, line and proof. One piece, one small pull request.

**3. New drawings for your games.** We drew the objects and the bosses in the style of the fighters. The rules are yours and stay; only the picture changes. Read "The shared drawings" in [AGENTS.md](../AGENTS.md) first.

**New on December 24:** the attacks that had no drawing now have one. Cuca, Curupira, Saci, Iara and Mula got 43 new moves and objects (the pot, the jays, the roots, the bush, the flame), and their cards say which one goes with each attack. If you already began one of them, run `git fetch kit` and `git merge kit/main` and read its table again: the old names did not change.

| card | where the drawings go |
|---|---|
| [props_harbour](props_harbour.md) | `conveyor`, `crane_stack` |
| [props_beach](props_beach.md) | `coconuts`, `beach_penalty`, `footvolley`, `kite_duel`, `crab_race`, `arm_wrestling` |
| [props_south](props_south.md) | `pine_nuts`, `snow_day`, `capybaras`, `tram`, `arm_wrestling` |
| [props_party](props_party.md) | `drum_circle`, `kitchen`, `carnival_float`, `rope_pull`, and the new `clay_pot` |
| [boss_art_cuca](boss_art_cuca.md) | `cuca` |
| [boss_art_iara](boss_art_iara.md) | `iara` |
| [boss_art_curupira](boss_art_curupira.md) | `curupira`, on the branch of #26 |
| [boss_art_saci](boss_art_saci.md) | `saci`, on the branch of #33: it also solves the new face |
| [boss_art_mula](boss_art_mula.md) | `mula` |
| [boss_art_boitata](boss_art_boitata.md) | `boitata`, the hardest: leave it for the end |

**Still to do in the drawings:** `art_drifter` has 4 of its 36 moves done. If the other 32 need nothing, say so in a pull request; if they do, they are yours.

**4. The second set: 18 pieces, nobody has begun it.** They follow [AGENTS.md](../AGENTS.md), like the others. One row is one round of three.

| boss | bonus stage | party game for two |
|---|---|---|
| [boto](boto.md) | [clay_pot](clay_pot.md) | [tapioca_flip](tapioca_flip.md) |
| [lobisomem](lobisomem.md) | [bonfire_jump](bonfire_jump.md) | [dance_off](dance_off.md) |
| [mapinguari](mapinguari.md) | [fish_market](fish_market.md) | [marbles](marbles.md) |
| [boi_bumba](boi_bumba.md) | [laundry](laundry.md) | [mechanical_bull](mechanical_bull.md) |
| [matinta](matinta.md) | [roof_leaks](roof_leaks.md) | [hammock_war](hammock_war.md) |
| [loira](loira.md) | [cheese_wheels](cheese_wheels.md) | [sack_race](sack_race.md) |

**5. Weathers, a second one for each city.** The first ones stay. These are other days in the same street.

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
