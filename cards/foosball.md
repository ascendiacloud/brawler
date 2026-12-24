# foosball: Table football

**Kind** party game for 2, 3 or 4 friends. **City** `santos`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new foosball bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** Table football with real people on the bars. The fighters hang on iron rods with straight legs and stiff arms, turn when they are turned, and take it like men of wood.

**How to play.**

- The pad pushes your rod up and down: all your players move together. Any button turns it, short for a pass, held first for a hard shot.
- The ball rolls, jumps and gets stuck. Then whoever is next to it may shake the table.
- Whoever spins the rod like a propeller loses it: it turns by itself for two seconds, with a dizzy fighter on it.

**Points.** Goals. A goal straight from the rod at the back counts double. After each goal the ball is faster.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece. He leaves the middle open when he is excited. |
| 2 | Each has two rods, one at the back and one at the front, and both move together. |
| 3 | One against two: the single one has both rods and the better side of the table, and the places change after each goal. |
| 4 | Two against two, one at the back and one at the front. |

**The funny moment.** The ball hits a hanging fighter in the stomach. He says nothing. He turns once around the rod, slowly, and comes back up with the ball in his teeth.

**The end.** The last ball is golden, and then all rods spin at once. With the last goal the table tips, everybody slides down the field into the goal, and only the ball stays outside.

**Drawings.** By code. Two rods for each side, the field seen a little from above, with worn paint and a coin slot without any writing. The fighters may use `Hero.CLOTH` for their shirts.

**What cannot happen.** A ball that disappears under a player for longer than half a second. A dead place in which it lies for ever: after two seconds the table tilts by itself. Shirts of a real team. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check foosball` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Count the goals in ten matches with 2 and with 4. A match without any goal is boring, so write down how many there were. Films with 2 and with 4.

**What to look at in the film.** The ball: does it roll, does it bounce with weight? And one goal from the back, with the turn of the rod before it.
