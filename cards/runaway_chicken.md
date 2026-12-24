# runaway_chicken: The runaway chicken

**Kind** party game for 2, 3 or 4 friends. **City** `salvador`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new runaway_chicken bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** A chicken has escaped from the market. She is faster than everybody, clearly cleverer, and she knows it. Catch her and hold her in your arms: as long as you carry her, you get points, and all the others are after you.

**How to play.**

- Run up to her from two sides, or let her come. Guard opens the arms: she runs into them.
- Whoever carries her is slower, and she wriggles: press left and right in turn to calm her.
- A shove from a friend is enough, and she flies off, flutters, lands on an awning or a head and looks down at everybody.

**Points.** Points for each second with the chicken in your arms. Catching her in the air is worth three seconds.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece and always falls for her feints. |
| 2 | One against one. She also runs away from whoever is ahead on points. |
| 3 | All against all. |
| 4 | All against all, and after half of the time her sister arrives. |

**The funny moment.** She stops, scratches, looks away. Everybody jumps at the same time. She takes one step to the side, and there is a heap of fighters with a chicken on top.

**The end.** She lays an egg, right in the middle of the street, and everybody stops. Whoever stands closest gets it as a prize. It cracks, and a chick looks out and follows him everywhere.

**Drawings.** By code. She is the star: a round body, a red comb that lags behind, a neck that stays still while the body walks, quick eyes. `party/sweet_1` and others may lie about as grains that attract her.

**What cannot happen.** **Nobody ever hits the chicken.** A blow at her only makes her jump and scold. She is never hurt, squeezed, eaten or cooked. A chicken that runs in straight lines. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check runaway_chicken` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Test it also with a bot that always runs straight at her: it must catch her much less often than one that cuts her off. Films with 2 and with 4.

**What to look at in the film.** Her feints: a look, a stop, a turn. Do you believe that she thinks?
