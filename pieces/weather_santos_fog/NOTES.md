# Fog in the harbour (weather_santos_fog)

Early morning in Santos, and the harbour is gone. Everything above the quay is a pale grey and gold white, opaque, so the painted purple storm sky and its bolt are gone at every camera place, in the painting and in its mirror. The fog stops exactly at the top of the quay wall, the two iron posts, the coiled ropes and the containers: their outline was measured once from the painting outside the game and is written in the code as a list of points, so the posts, the ropes and the containers stand in front of the white.
Three curtains of fog lie at three depths, each with its own drift, its own slow billows and its own parallax; the nearest stands just behind the quay and lies on the water. The cranes of the painting were traced as lines, and each crane shows as a grey shape for a few seconds now and then, on its own slow rhythm; a far chimney with a thread of smoke does the same. Long thin wisps drift high up, and a warm place in the white shows where the low sun is. The water is milk, almost flat, with a few long ripples. The street keeps its wet stone, but its orange lights are veiled one by one, and a light haze lies on the quay and the containers, so the fighters stand out more than without the weather. Thin threads of mist lie on the street, never higher than an ankle; a few pass at the very front, below everyone's feet.

Every 12 to 15 seconds (decided in `tick`) a horn sounds, far away and low. Then a light shows very high in the white: the masthead. Then a vast soft shadow condenses under it and starts to slide, and only then it becomes a bow: a grey wall without detail, its stem raked forward, as high as the cranes, with white water at its foot. The fog parts ahead of the stem and closes behind it in slow rolling curls. The hull passes as a wall, then the block of the bridge and a raked funnel come by, high and dim, and the fog swallows it all again. Its wave runs over the milk and reaches the quay a few seconds after the stem passed, slapping the wall with a white lip and a few drops along the stone. The ship comes from the left or the right, by chance, and passes behind the containers.
Between the ships, a gull comes out of the white, glides down and sits on one of the iron posts (the shared drawing `gull`), looks left and right, calls, crouches and flies back into the white. Drops hang from the coiled ropes, swell and fall. Small waves lap against the wall every few seconds.

Nothing flashes: the only light is the masthead, which comes and goes over seconds. No words and no sign on the ship. The light version has one curtain and the pale sky, the ship with less blur and no curls, fewer threads and ripples; in the checks it cost 40 to 65 % of the full one.

## Looks

Filmed six times, looking at every contact sheet, full-size stills, closeups of the ship and of the gull landing, and a crop of the water band each time. After each film every frame was also scanned by a small script for purple pixels where the fog should be (`bash kit.sh check weather_santos_fog`: GREEN).
What the films changed:
- First film: in some frames the left part of the sky was not covered and the purple sky and the bolt showed through (an edge case of a number exactly at the screen edge). Fixed; the scan finds no purple sky in any frame since.
- The cranes first looked like a pencil drawing (thin lines), then like glowing double lines; they are now soft solid grey silhouettes, thicker, and each one is gone most of the time.
- The floor veils were round discs that looked like spots of light; they are now flat ellipses over each orange reflection.
- The curls behind the ship were rings and read as soap bubbles; they are now soft puffs that roll around a centre.
- The hull was one flat grey; it now has a darker lower half in two soft steps, a two-tier bridge and a raked funnel, and a white foam line at the stem.
- The water first was the whitest place of the picture, so the ripples and the wave of the ship could not be seen; the curtains now stop at the waterline and the milk is a little greyer than the fog, so the wave reads as it runs to the wall.
- The orange fighter was hard to read in front of the red container; a light haze on the containers fixed it. The container tops were lowered by 2 px in the outline, because a 1 px line of veiled sky showed above them.

One picture of this film beside one of `weather_santos` (storm with the bolt and the purple sky, against the white with the grey ship) reads as two different days at once.

## Weak points and what I would do next

- The fog is drawn as stacked polygons with stepped edges; over the hull the steps of the near curtain show as wavy contour lines. It fits the pixel style of the painting, but a softer edge would look more like fog.
- The cranes are my own tracing of the painted ones, as lines; they match the places and the shapes, not every strut.
- The gull lands on one of the two posts of the painting; when the camera is far to the right, the post (and the gull) is at the left edge of the picture, partly out of it.
- The fog parting ahead of the stem is subtle: it shows mostly as the near curtain dipping where the bow is about to come.
- The first ship of the film comes from the right, so it is behind the containers for its first seconds; the light comes first, so it still reads.
- The sounds (horn, slap, lap, gull) were made by numbers and were not listened to; nothing was played by hand.
- Next: a softer feathered edge for the curtains, and a second, shorter horn from the ship when it is closest.
