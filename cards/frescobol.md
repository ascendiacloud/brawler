# frescobol: Do not drop it

**Kind** party game for 2, 3 or 4 friends. **City** `rio`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new frescobol bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** Two wooden rackets, one ball, and no net. In this beach game nobody wants the other to miss: the two of them play together, and they count. With four, the rival is the pair beside them.

**How to play.**

- Any button strikes. The ball comes with a ring that closes around it: strike when it closes.
- Exactly on time gives a flat, fast ball that is worth more and harder for your friend. A bit early or late gives a high, easy one.
- When the ball falls, it costs a second: run, pick it up, serve, and laugh.

**Points.** One point for each strike, two for a fast one. The longest series of the match brings a bonus at the end.

| friends | how |
|---|---|
| 1 | The friend belongs to the piece, and gets tired like a person. |
| 2 | One against the other after all: both strike the same ball, but each one collects the points of his own strikes, and whoever drops it loses the last three. |
| 3 | In a triangle. The ball goes round, and after a gust of wind it turns the other way. |
| 4 | Two pairs, side by side, each with its own ball. Now and then the two balls meet in the air and change places. |

**The funny moment.** The ball flies into a parasol, disappears, and comes out on the other side with a sun hat on.

**The end.** The ball burns like a comet. The last strike of each pair goes straight up, everybody looks after it, one, two, three, and the pair that catches it on the racket gets everything twice.

**Drawings.** `beach/ball` is too big: the ball here is small, by code. The rackets have a wooden grain and a handle with tape.

**What cannot happen.** A ball that is too fast to be seen against the arches: give it a dark outline and a tail. A pair that can win by playing only safe balls. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check frescobol` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Count the longest series of the bots with 2 and with 4 in ten matches, and write it in `NOTES.md`. Films with 2 and with 4.

**What to look at in the film.** The rhythm of a long series: strike, flight, strike. Does it get faster in a way that you can feel?
