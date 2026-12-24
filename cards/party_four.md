# party_four: the party games for three and four friends

**Kind** a change to twelve finished party games. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then one branch per game from `kit/main`

**The idea.** Up to four friends sit in front of one game, and today two of them watch. Your twelve party games are good with two. Now they get room for three and four, without changing anything for two.

**What is ready.** The kit now takes three and four players: colours, places, points, keys, `check` and `film`. Look first at `pieces/_example_party`: one small game that works with 1, 2, 3 and 4. Run `bash kit.sh film _example_party 4` to see it.

**What to do, game by game.** One pull request per game, in this order: the first ones are the easiest.

| game | with 3 | with 4 | on the screen | care |
|---|---|---|---|---|
| `pine_nuts` | all against all | all against all | Four baskets, with more cones and jays for more people. | The pile that covers the eyes must stay in the colour of its owner. |
| `kite_duel` | all against all | all against all | One roof for each, four lines. A kite can cut any other. | The lines already cross with two. Give each line the colour of its owner, and keep the kites of the four at different heights at the start. |
| `soapbox_race` | all against all | all against all | As many lanes as carts. Two new carts: a fridge door on wheels, a boat. | Two carts in one lane hide each other already. Whoever is behind is drawn a little higher. |
| `footvolley` | the winner stays: whoever drops the ball goes out, and the third one comes in | two against two | With 3, the one who waits sits on the sand and counts the points on his fingers. | With 4, the ring on the sand says to which side the ball goes, and a mark over a head says whose ball it is. |
| `snow_day` | all against all | two against two | With 3, a third cover in the middle, at the back. | The same friend must not be hit by both others without a rest: the second of laughing protects him, as now. |
| `rope_pull` | three pulls, each time another pair; the third plays the drum | two against two, two on each end | With 3, the drummer in the red head wrap gives his place to the player: his button strikes the drum, a little earlier or later than expected. | With 3 always play all three pulls, so that everybody drums once. With 4, the pull is the average of the two partners. |
| `arm_wrestling` | three rounds, each time another pair | a tournament: first pair, second pair, final | It has three rounds already, so the time stays the same. Whoever waits stands behind the barrel and shouts. | Everybody gets at least one round. The marks 500, 500 and 800 stay. |
| `beach_penalty` | 6 kicks: everybody kicks twice and keeps twice | 8 kicks: everybody kicks twice and keeps twice | The others wait in a line, and the next one already walks to the ball. | The change of places must be quick, or the match gets longer than allowed. |
| `drum_circle` | in the circle: one invents, the next one answers and adds a beat | the same, one more drummer | Drums for everybody, in a half circle. The pandeiro flies to whoever is next. | The phrase still ends at seven beats. Whoever fails loses the points of that turn, not the game. |
| `crab_race` | three smaller crabs, three lanes | two crabs with two riders each: one has the left claw, the other the right one | The rider behind holds on to the one in front. | With 4, a tap at the wrong moment by one of them ties the legs of the crab. That is the joke of the game: show who did it. |
| `barbecue` | three grills with three skewers each | two grills with two cooks each | With 4, one cook at each end of the grill. | The meat is small already: do not make it smaller. If three grills do not fit, leave out 3. |
| `crane_stack` | three towers | two towers, two friends on each crane, one container each in turn | With 3, the towers stand closer together. | A tower that falls must never touch the next one. If three towers cannot be read, leave out 3. |

A better idea for one of them is welcome: say it in one line in the pull request. If a game gets worse with three or four, leave it at two and say why. That is a good answer too.

**How to do it.**

1. Write down the result of `bash kit.sh check <id>` before you begin.
2. Look for everything that knows only two: `1 - i`, `[0, 0]`, `for i in 2`, `if i == 0`, two fixed places, two fixed colours, `s.score[1]`. Change these first, with `s.players` still at 2, and run `check`: nothing may have changed.
3. Add `"players": 4` (or 3) to `info()`, the places and the turns of the table, and a bot that can play every place.
4. In the first second and a half, a small arrow in his colour over the head of each player. With four, everybody first asks: which one am I?

**What must not change with one and two.** The rules, the length, the places, the pictures. The lines of `check` for 1 and 2 players have the same numbers of ticks and the bot has the same score as before you began, to the last point.
A test of ours shows that the kit itself changed nothing there. So if one of your numbers moves, it comes from your change.

**How to prove it.** `bash kit.sh check <id>` GREEN: now it plays with 1, 2, 3 and 4, and shows how often each place wins with the bot. Four numbers close to each other are what we want; if one place wins far more than the others, the start is not fair.
Films with 2, 3 and 4 (copy the result before the next one: a new film replaces the old one). In `NOTES.md`, a part "Three and four": how it is played, the wins by place, and the old and new numbers for two.

**What cannot happen.** Somebody who waits longer than ten seconds. Somebody who is out until the end: whoever loses comes back or makes trouble for the others. Four fighters in one heap where nobody finds his own. Smaller things, only to make four fit.

**What to look at in the film.** Stop the film with four at any second: can you point at each of the four at once? Then the end: is it clear who won, also when two did?

**When all twelve are done.** The bonus stages that are played together (`kitchen`, `coconuts`, `carnival_float`, `conveyor`, `tram`, `capybaras`) can take four in the same way: more to do for more hands, the same length, one common score.
