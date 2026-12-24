# photo_booth: The photo booth

**Kind** party game for 2, 3 or 4 friends. **City** `curitiba`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new photo_booth bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** Four people in a photo booth that was made for one. On the screen a black shape shows how you have to stand, and the camera counts down. Three, two, one, and whoever does not fit into the shape is in the picture anyway.

**How to play.**

- The shape hangs in front of you. The pad moves the body and leans it, punch lifts one arm, kick one leg, jump makes you small, guard crosses the arms. Hold the pose.
- The more of the shape you fill, the greener its edge gets.
- Four seconds for each picture, then a bit less. You can also push with your elbow, and then your friend is out of the shape at the flash.

**Points.** By how much of the shape is filled, 0 to 100, and a bonus for the best one. The last picture counts double.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece. He takes himself very seriously and always looks into the wrong direction. |
| 2 | Two shapes side by side, each has his own. |
| 3 | Three shapes. In one of the pictures all of them must swap places. |
| 4 | Four shapes, overlapping. In the last picture there is one single big shape that all four must fill together, and then only the elbows decide who gets most of it. |

**The funny moment.** After each picture the photo drops out, still wet: everybody with closed eyes, an elbow in a face, and in the background a jay that has not been there before.

**The end.** The strip with all the photos comes out, longer and longer. It unrolls across the street, and the winner gets the best picture, in a golden frame, as large as a house.

**Drawings.** `south/jay` for the guest in the background. The booth by code, with a curtain and a stool that turns.

**What cannot happen.** A white flash over the whole picture: the flash is a soft light at the edge, never more often than once in four seconds. Shapes that no pose can fill. A shape of a rude gesture. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check photo_booth` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Measure how much a bot that stands still fills on average: it must be much less than the bot that plays. Films with 2 and with 4.

**What to look at in the film.** The photos: would you save one of them? And the second before the flash: does everybody hurry?
