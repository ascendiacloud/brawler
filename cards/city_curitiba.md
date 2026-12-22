# city_curitiba: Curitiba

**Kind** street. **Guide** [CITY.md](../CITY.md). **Start** `bash city.sh inspect curitiba`

**The place.** Curitiba, a lake park with tall araucaria pines, the glass greenhouse, the tube-shaped bus stop, the old square with coloured houses. The players cross it from left to right, slowly, and fight at each stop: they have time to see everything.

**Where to begin.** We already know of these, all still open. Boxes are [x, y, width, height] in the panel:

- Seam 1-2, the worst of all: bushes, branches and flowers are mirrored and half faded, panel 1 [2070, 0, 102, 480] and panel 2 [0, 0, 80, 480]. Give each pine its own whole branches, and let one bush end before the pink tree begins.
- Seam 1-2: two road arrows, one mirrored and half faded, y 585 to 630, and the grass that turns into pavement near y 470.
- Seam 2-3: an arrow and its mirror image, y 585 to 630, panel 2 [1995, 582, 177, 50] and panel 3 [0, 582, 195, 50].
- Both seams: the second row of road paint, y 540 to 556, mirrored around the seam.
- Panel 3, near x = 0 [0, 280, 60, 90]: a low pine crown with no trunk between the bus stop and the tent.
- Panel 2 [1810, 380, 60, 100]: the handrail of the bus stop is doubled. Behind it the bus ends without a back.
- Panel 3: mist between the houses and the pines. Good, but look for hard edges in it.

Then look at every piece of `inspect` for what we did not see.

**What must stay.** The greenhouse, the flag (animated) and the pines: they are what makes this city. People, colours and light too.

**What cannot happen.** Letters, numbers or logos. A new object on the road. A change inside a red box. A blurred patch instead of a repair. A seam
that moved ten pixels to the side.

**What to look at in `compare`.** First `street.png`: can you point at the two seams? Then the seams at twice the size: does each object
have an outline, a place to stand and one light?
