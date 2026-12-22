# city_porto_alegre: Porto Alegre

**Kind** street. **Guide** [CITY.md](../CITY.md). **Start** `bash city.sh inspect porto_alegre`

**The place.** Porto Alegre, the lake at sunset with the old power plant, the public market with trams, a square with purple trees and a fountain. The players cross it from left to right, slowly, and fight at each stop: they have time to see everything.

**Where to begin.** We already know of these, all still open. Boxes are [x, y, width, height] in the panel:

- Seam 1-2, the worst of all: a ghost tree. Panel 1 [2095, 40, 77, 175] is a transparent mirrored branch in the sky; the trunk of panel 2 [0, 100, 60, 110] ends in a point in the air. Give the branch a real trunk behind the green tree, or remove it.
- Panel 1 [2040, 415, 50, 90]: the ghost of the foot of a lamp post on the pavement. Panel 1 [2110, 360, 62, 70]: faded flowers over a wall.
- Panel 1, from x = 1850 to the end: everything turns grey and blue, sky and road, and warm again in panel 2. Bring the light over gradually.
- The tram rails on the road, y 535 to 560, fade away near panel 2 x = 1800 and come back near panel 3 x = 380. Either they run the whole way or they turn away.
- Panel 1, sky and road: a regular pattern of small dots, like printed paper. Smooth only the dots, not the clouds.
- Panel 2: two trams, one at each end. Fine, but look at the right one, x = 1820: its front has a pale halo.

Then look at every piece of `inspect` for what we did not see.

**What must stay.** The chimney, the dome of the market and the fountain. The drawing is softer than in the other cities: keep it so. People, colours and light too.

**What cannot happen.** Letters, numbers or logos. A new object on the road. A change inside a red box. A blurred patch instead of a repair. A seam
that moved ten pixels to the side.

**What to look at in `compare`.** First `street.png`: can you point at the two seams? Then the seams at twice the size: does each object
have an outline, a place to stand and one light?
