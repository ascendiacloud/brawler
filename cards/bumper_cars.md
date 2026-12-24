# bumper_cars: Bumper cars

**Kind** party game for 2, 3 or 4 friends. **City** `porto_alegre`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new bumper_cars bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** The old bumper cars of the fair stand by the river again. Little speed, thick rubber, and very bad manners. The best hit is the one from behind, while the other laughs about somebody else.

**How to play.**

- The pad steers. A held button lets the car run; letting go and pressing again gives a short burst.
- What counts is who hits whom: with the front into the side or the back. Nose against nose, both bounce off and nobody gets anything.
- The pole at the back draws sparks from the net above. Whoever drives over the bright plate has one strong burst.

**Points.** Points for every clean hit, more for the harder one. Three on the same friend in a row are worth nothing: change over.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece and always takes the long way round, to come from behind. |
| 2 | One against one, with two empty cars that roll around and get in the way. |
| 3 | All against all, with one empty car. |
| 4 | All against all. In the last ten seconds the lights go out, and each car has two headlights. |

**The funny moment.** A hit from behind makes the driver jump up from the seat, hang in the air for a moment, and land the wrong way round. He then drives backwards for two seconds, and the buttons are not to blame: only he looks the other way.

**The end.** The power fails: all cars roll out slowly, in silence, the last sparks. One car still touches another, very softly, clink. This one counts five times.

**Drawings.** By code. Each car in the colour of its player, with a rubber ring, one headlight that squints, and a pole with a spark.

**What cannot happen.** Cars that slide like ice: they turn first and then go. A corner in which somebody is hit again and again. Flashing lights: the blackout comes softly. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check bumper_cars` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. In ten matches with four bots, count the hits that each one gives and takes. Nobody should take more than half of all of them. Films with 2 and with 4.

**What to look at in the film.** The bounce: rubber pressed in, a stop, apart, and the head of the driver after it.
