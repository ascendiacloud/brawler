# city_salvador: Salvador

**Kind** street. **Guide** [CITY.md](../CITY.md). **Start** `bash city.sh inspect salvador`

**The place.** Salvador, the old town by day: street market, iron market hall, blue church, cooks with big pots. The players cross it from left to right, slowly, and fight at each stop: they have time to see everything.

**Where to begin.** We already know of these, all still open. Boxes are [x, y, width, height] in the panel:

- Seam 1-2: a flower vase and its faded mirror image, panel 1 [2070, 330, 102, 155] and panel 2 [0, 330, 50, 155]. One whole vase should stay.
- Seam 1-2: the stones of the road change size and light at the seam, y 515 to 724. Seam 2-3: the light spots on the road, y 525 to 575, are mirrored.
- Last rows of panel 2, y 715 to 724: a jagged darker border under the road, and the same at the end of panel 1. Look at the other panels too.
- Seam 2-3, panel 3 [0, 0, 60, 290]: the iron arch of the market hall dissolves into the house. Give the hall a clean end: a column or a wall.
- Panel 3, top right: the tree comes out of the roof tiles. Look whether the trunk has a believable place to stand.

Then look at every piece of `inspect` for what we did not see.

**What must stay.** The church, the cooks and the row of coloured houses. The steps and the crosses stay as they are. People, colours and light too.

**What cannot happen.** Letters, numbers or logos. A new object on the road. A change inside a red box. A blurred patch instead of a repair. A seam
that moved ten pixels to the side.

**What to look at in `compare`.** First `street.png`: can you point at the two seams? Then the seams at twice the size: does each object
have an outline, a place to stand and one light?
