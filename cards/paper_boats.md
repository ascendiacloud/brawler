# paper_boats: Paper boats

**Kind** party game for 2, 3 or 4 friends. **City** `porto_alegre`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new paper_boats bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** It has rained, and a small river runs along the kerb. Everybody folds a boat, puts it in, and runs along on the pavement: with stamps and splashes he brings it to the lake, before it gets soaked.

**How to play.**

- Your boat floats by itself. Stamp with kick behind it, and a wave pushes it. A punch on the water turns it.
- Paper gets wet: every splash that hits a boat, also your own, makes it heavier and lower. Under a dry roof it recovers.
- Leaves, a bottle cork and a drain with a whirl are on the way. The whirl can also throw a boat forward, if it goes in at the right angle.

**Points.** The order at the end, and extra for a boat that is still dry. Whoever sinks folds a new one, from a dry spot a little behind.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece. He looks after his own boat and forgets his feet: he often falls. |
| 2 | Two boats, one gutter. |
| 3 | Three boats. The gutter opens to the full street in the middle part. |
| 4 | Four boats, two on each side of the street, and after half of the way both streams come together. |

**The funny moment.** A duck joins in. It swims behind the last boat, very seriously, and pushes it with its beak.

**The end.** All boats shoot over the edge into the lake, fly for a moment, in slow motion, and land. The best one sails into the sunset, with a tiny captain on it who salutes.

**Drawings.** By code. A paper boat has folds and a lighter inside; when it is wet it hangs at the edges and gets dark from below.

**What cannot happen.** A race that is decided at the start. Water that looks like a blue band: it has streaks, foam at the kerb and a mirror of the sky. Writing on the paper. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check paper_boats` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Test it also with a bot that stamps all the time: its boat must sink. Films with 2 and with 4.

**What to look at in the film.** The boats on the wave: do they rise and dip a moment after it? And a boat that slowly gets wet: do you see it before it sinks?
