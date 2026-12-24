# tube_chairs: The last seat

**Kind** party game for 2, 3 or 4 friends. **City** `curitiba`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new tube_chairs bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** The bus stop of this city is a glass tube, and it has one seat too few. When the music stops, everybody wants to sit. With elbows, but politely.

**How to play.**

- Walk around the row of seats. Whoever stands still for too long is pushed on by the conductor.
- Music off: go to a seat and press any button to sit down. Whoever presses too early sits down on the floor.
- A small shove with a blow moves somebody away from a seat, but costs you a step as well.

**Points.** Everybody who sits gets points. Whoever is left without a seat gets none, but he chooses where the next seat disappears.

| friends | how |
|---|---|
| 1 | Three passengers from the piece play with you: a lady with shopping bags, a boy with headphones, a man who is asleep and still always finds a seat. |
| 2 | One seat for two, five rounds, and the seat stands somewhere else each time. |
| 3 | Two seats, then one, then two again: nobody is out for a whole match. |
| 4 | Three seats, then two, then one. After that everybody is back for a last round. |

**The funny moment.** Two of them land on the same seat. It creaks, they look at each other, and it folds up with both inside.

**The end.** The bus arrives, the doors open, wind, and one golden seat comes out on rails and drives through the tube, all the way, while everybody runs behind it.

**Drawings.** By code. The tube is rounded glass with ribs and a light line; the bus is red. No numbers, no names of lines, no signs of a company.

**What cannot happen.** Glass that hides the fighters. A seat that belongs to the nearest one without a chance for the others. Somebody who is out until the end. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check tube_chairs` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Look at the distance of every player to the seat when the music stops: on average it must be the same for all places. Films with 2 and with 4.

**What to look at in the film.** The second when the music stops: silence, a look, the rush. And the ones who sit down on the floor.
