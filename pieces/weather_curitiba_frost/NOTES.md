# Frost (weather_curitiba_frost)

The coldest morning of the year by the lake. The lawn is white: frost lies only on the painted grass (found by reading the painting offline and written into the code as rows), thick deep inside the lawn and thinner at its edges, with a grain of small crystals. A pale blue veil lies over the pink sky. The bench wears a skin of ice, the lamp glass is milky with frost ferns, the puddles on the path are sheets of ice. Tiny points sparkle on the frost, each on its own clock, a few at a time. Thin threads of vapour rise from the lake, straight up, because there is no wind.

Then the sun comes over the buildings. A line of warm light walks over the lawn, outward from under the sun (it stands over the seam of the painting and its mirror), slanted because the far grass gets the light first. In front of it everything is still white; just behind it the frost turns golden, drops shine for a moment, and the grass turns green, the deep grass first and the edges last. Under the big pine the frost holds three times longer, in its shade. When the line reaches the bench, the seat drips while its ice melts.

A lavender cloud is seen coming for a few seconds, then slides in front of the sun (it is drawn only where the painting shows sky, so it stays behind the buildings). The light goes away over a second, the air turns blue again, and the frost comes back, growing in from the edges of the lawn in small needles, with tiny tinkles. When the cloud leaves the sun, the light comes back as a new line walking out from under the sun. The next cloud comes thirteen to twenty-five seconds later and covers the sun for its own time; all of these times are drawn in `tick`.

Life: a jay (the shared drawings `jay` and `jay_flying`) flies in and lands on the bench. If the seat is still icy it slips sideways, leaning back and wobbling, then stands puffed up and looks back at the ice, offended, and shakes itself so that drops fly. Later it flies away, and another one comes after ten to seventeen seconds, on one of the two benches. Now and then the thin ice of a puddle breaks by itself: a star of cracks in six ticks, with a small crack sound (only puddles the camera can reach are chosen).

The street where the fighters stand stays clear; only a thin line of frost lies on the top of the far curb. Nothing is drawn in front of the fighters. Nothing falls from the sky. The light version keeps the frost and the line of light (fewer rows and columns), the bench ice, the puddles and the cloud; it has no needles, vapour, bird, sparkles, drops or cracks, and `check` measures it at about a third of the full version.

## Looks

Filmed six times, looking at the contact sheets, full-size stills and zoomed crops each time (the line of light on the lawn, the jay landing and slipping, a puddle cracking, the frost growing back). Also put a still beside a frame of `weather_curitiba`: white lawn and blue morning against green lawn with mist banks and pine branches, two different days at a glance.
What the films changed:
- First film: the frost read well, but the warm light had a hard vertical edge through the sky and the street, like a spotlight; the line of light itself could not be seen; the cloud was a flat stepped shape cut by the buildings and read as a mountain; the puddles were bright blue discs. Gold-tinting the frost also pushed the frame time over the limit (6 ms); the frost is now read from the bands once per frame and drawn as colour strips, under 2 ms.
- Second film: the sky now warms with the whole sun and only the ground follows the line, softened; the seam of light became visible but stood over the lake like a searchlight, and the cloud looked like a flat lens.
- Third film: the seam is drawn only on the grass; the cloud is made of round puffs with a gold rim. The first jay landed right behind the film's walking fighter, and slipped with its wings out (the flying drawing).
- Fourth film: the first jay comes later and lands at about 6 s, on the seat while its ice is melting; it slips with the standing drawing, leaning back and wobbling, and then looks back at the ice. Cracks are chosen only among the puddles the camera can reach.
- Fifth and sixth films: the drops in the melting band are brighter and also show on the golden frost; storyboard written to match the film; the last film is the one of the final code.

## Weak points and what I would do next

- The drawing `jay_flying` carries a pine nut in its beak. The card asks for none of the pine nuts of the other Curitiba weather; here it is only the small nut of the shared drawing, seen while the bird flies in and out. A flying jay without a nut would fix it.
- The frost is a translucent wash with a grain over the painted grass, not drawn rime; up close the grass still shows faintly through it.
- The frost and the light are kept in bands 32 px wide, so the line of melt is soft, and the needles are small marks at fixed points rather than crystals that really grow.
- The warm seam on the grass also lies over the lower part of the two flowering bushes.
- The vapour threads are faint, and over the white far lawn they almost vanish.
- The cloud is made of 4 px columns: stepped edges in the pixel style of the painting. It stays above the buildings, so it covers the top of the painted sun rather than all of it.
- The jay is drawn larger than a real jay would be beside that bench, so that it can be read at game size.
- In the film (seed 7) only one puddle cracks on screen during the full part; the others crack off screen or in the light version.
- No breath clouds over the lawn: the card allows them, I left them out.
- The sounds were made by numbers and were not listened to; nothing was played by hand.
- Next: frost that grows as real branching needles from the lawn edges, and rime on the pier railing.
