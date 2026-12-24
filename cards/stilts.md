# stilts: On stilts

**Kind** party game for 2, 3 or 4 friends. **City** `rio`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new stilts bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** Everybody on stilts, as high as the first floor. It looks elegant for exactly one step. Whoever stays up longest and collects the most flags from the line is the king of the party.

**How to play.**

- Punch moves the left stilt, kick the right one. One after the other you walk; twice the same one, and you stand with your legs apart.
- The body leans, slowly and then faster. Left and right bring it back. Do not wait until you are already falling.
- The flags hang at the height of your hands. A shove with guard gets the neighbour into trouble, and yourself as well.

**Points.** Every flag. A fall costs nothing but time: three seconds until you are up again. Whoever never fell gets a bonus.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece. He wobbles all the time and hardly ever falls, which is annoying. |
| 2 | Two on one street, the flags in the middle. |
| 3 | Three. |
| 4 | Four. The flags hang in two rows, and whoever falls can take others with him, if they stand too close. |

**The funny moment.** Somebody begins to tip over, and it takes very long: he walks with the arms, blows the wind away, stands on one stilt, saves himself, breathes out, and is tipped over by a butterfly.

**The end.** The line comes down and a street band passes below, between the stilts. Everybody must march in time with it. The last one standing bows, too low.

**Drawings.** `party/feather_1`, `party/feather_2` and `party/lights` for decoration. The stilts by code, wood with bands of cloth, trousers that reach down to the floor and flutter.

**What cannot happen.** Heads outside the picture: the fighter plus the stilts must fit, with room above. A fall that hurts: he lands sitting, in a cloud of confetti. A lean that cannot be seen in time. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check stilts` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Test it also with a bot that never corrects the lean: it must fall within a few seconds. Write in `NOTES.md` how many. Films with 2 and with 4.

**What to look at in the film.** The body on top: does it arrive later than the feet? And one near fall that ends well.
