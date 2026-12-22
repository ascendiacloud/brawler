# city_santos: Santos

**Kind** street. **Guide** [CITY.md](../CITY.md). **Start** `bash city.sh inspect santos`

**The place.** Santos, the port in a storm: cranes, ships, coffee sacks, a warehouse, wet floor with golden reflections. The players cross it from left to right, slowly, and fight at each stop: they have time to see everything.

**Where to begin.** We already know of these, all still open. Boxes are [x, y, width, height] in the panel:

- Seam 1-2: a road arrow of panel 1 is cut with a knife at the seam, panel 1 [2005, 600, 167, 26]; panel 2 does not continue it. Cover it with wet road.
- Panel 1 [1815, 210, 40, 330]: the left edge of the stacked containers is half faded, with the rope and the sea showing through.
- Panel 1 [2110, 200, 62, 290]: look at the hill, the sea and the wall behind the containers, up to the seam.
- Seam 2-3: the wall of the warehouse ends in a hard vertical line at panel 3 x = 20, from the sky down to the green container. Give it a real end: a steel column with its edge lit.
- The reflections on the road should stand under a lamp. Check each one: a golden reflection with no light above it is `wrong light`.
- Panel 2: two hooks, two yellow cranes and many beams. Look for beams that end in the air.

Then look at every piece of `inspect` for what we did not see.

**What must stay.** The lightning stays. The coffee sacks stay in front of the water. People, colours and light too.

**What cannot happen.** Letters, numbers or logos. A new object on the road. A change inside a red box. A blurred patch instead of a repair. A seam
that moved ten pixels to the side.

**What to look at in `compare`.** First `street.png`: can you point at the two seams? Then the seams at twice the size: does each object
have an outline, a place to stand and one light?
