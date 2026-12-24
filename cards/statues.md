# statues: Statues

**Kind** party game for 2, 3 or 4 friends. **City** `salvador`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new statues bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** The drum plays: run. The drum stops: freeze, exactly as you are, even on one leg. The statue on the square opens one eye and looks who is still moving.

**How to play.**

- Run to the other side of the square and touch the bell. Press nothing when the music stops, or you go back a piece.
- The steps of the drum become slower before some of the stops, not before all of them.
- While everybody is frozen, one button makes a face at a neighbour. If he is close, he has to laugh, and wobbles: he must hold guard to stay still.

**Points.** The bell brings the most. Every stop that you survive brings a little. Whoever stood still on one leg gets double.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece and cheats now and then: he takes one more step, and gets caught half of the time. |
| 2 | Two lanes, with the statue in the middle. |
| 3 | The same, with three. |
| 4 | The same, with four. Close together, and that is exactly where the faces work best. |

**The funny moment.** A dove lands on the head of somebody frozen, turns around twice and sits down. Whoever does not move keeps it, and it brings luck: a small bonus when the music starts again.

**The end.** The last stop is a long one, three seconds. An ant climbs up a leg. Then the statue itself sneezes, falls off its base, and everybody runs to the bell at the same time.

**Drawings.** The statue by code: stone, on a base, of a very serious person with a hat, nobody known. `party/drum` for the drummer.

**What cannot happen.** A stop that nobody could hear or see: the music, the light and the drummer stop together, 20 ticks before the statue looks. A statue that looks like a real person or a saint. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check statues` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Test it also with a bot that never stops running, and with one that is always frozen: both must come last. Films with 2 and with 4.

**What to look at in the film.** The poses in the moment of the stop: are they funny? And the eye of the statue: do you see where it looks?
