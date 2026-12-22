# city_rio: Rio

**Kind** street. **Guide** [CITY.md](../CITY.md). **Start** `bash city.sh inspect rio`

**The place.** Rio, the white aqueduct with its yellow tram, a carnival shed with a golden macaw, a carnival street with a golden sun. The players cross it from left to right, slowly, and fight at each stop: they have time to see everything.

**Where to begin.** We already know of these, all still open. Boxes are [x, y, width, height] in the panel:

- Seam 1-2, the worst of all: the pink house of panel 1 fades into the wall of panel 2. Half a window melts at panel 1 [2110, 262, 62, 146] and panel 2 [0, 262, 45, 146]; the flowers are mirrored above it, panel 1 [2085, 0, 87, 270] and panel 2 [0, 0, 80, 270]; the blue tiles turn green, y 420 to 480. Decide where the pink house ends, give it a corner, and let the next wall begin.
- Seam 1-2: two road arrows, one mirrored and half faded, panel 1 [1995, 585, 177, 45] and panel 2 [0, 585, 150, 45]. Seam 2-3: an arrow and its mirror image, y 600 to 626.
- Both seams: the second row of road paint, y 540 to 556, mirrored around the seam.
- Panel 3 [0, 25, 190, 50]: a teal band with hard edges in the sky.
- Panel 3 [1860, 20, 260, 130]: ribbons that turn pale and thin in the middle of the leaves.
- Panel 1: the left arches and the roof of the yellow house. Look for lines that do not meet.

Then look at every piece of `inspect` for what we did not see.

**What must stay.** The arches, the tram, the macaw and the sun. The statue on the far hill stays tiny. People, colours and light too.

**What cannot happen.** Letters, numbers or logos. A new object on the road. A change inside a red box. A blurred patch instead of a repair. A seam
that moved ten pixels to the side.

**What to look at in `compare`.** First `street.png`: can you point at the two seams? Then the seams at twice the size: does each object
have an outline, a place to stand and one light?
