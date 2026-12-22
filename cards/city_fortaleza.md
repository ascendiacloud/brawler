# city_fortaleza: Fortaleza

**Kind** street. **Guide** [CITY.md](../CITY.md). **Start** `bash city.sh inspect fortaleza`

**The place.** Fortaleza, a beach promenade at sunset: lifeguard tower, fishing rafts with a sail, volleyball net, coconut stall, a deck with a barbecue. The players cross it from left to right, slowly, and fight at each stop: they have time to see everything.

**Where to begin.** We already know of these, all still open. Boxes are [x, y, width, height] in the panel:

- Seam 1-2: two road arrows, one mirrored and half faded, panel 1 [1985, 582, 187, 52] and panel 2 [0, 582, 172, 52]. **The example solves exactly this one**: copy `pieces/_example_city/1.png` and `2.png` over yours after `start`, with their boxes, and go on.
- Seam 1-2: the second row of road paint, y 540 to 556, mirrored around the seam. Panel 1 [1955, 538, 217, 22], panel 2 [0, 538, 245, 22].
- Seam 2-3: a road arrow and its mirror image, y 600 to 626. Panel 2 [1995, 598, 177, 32], panel 3 [0, 598, 195, 32]. The row above it, y 540 to 556, too.
- Panel 1 [745, 250, 75, 30]: a darker square of sea right at the horizon. At x = 840 the horizon jumps by a few pixels.
- Panel 1 [1640, 285, 60, 45]: a fisherman stands inside the flower bed.
- Panel 3 [2040, 435, 132, 25]: a pale smudge under the flower pot.
- Panel 2, curb near x = 100 to 180: tufts of grass that are half faded.

Then look at every piece of `inspect` for what we did not see.

**What must stay.** The pattern of diamonds of the pavement runs through the three panels at the same pace. The sun of each panel stays. People, colours and light too.

**What cannot happen.** Letters, numbers or logos. A new object on the road. A change inside a red box. A blurred patch instead of a repair. A seam
that moved ten pixels to the side.

**What to look at in `compare`.** First `street.png`: can you point at the two seams? Then the seams at twice the size: does each object
have an outline, a place to stand and one light?
