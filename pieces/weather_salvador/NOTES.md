# Sun and ribbons (weather_salvador)

Made by Claude (AI).

Noon at the market below the hill with the church. Two lines of wish ribbons hang from the pole to the tree. A cloud
stands in front of the sun at the start: the street is cool and blue and the ribbons hardly move. Then the edge of the
shadow slides away to the right and the gold comes behind it: shafts of light between the awnings, the shadows of the
ribbons on the stones, stones that glint and light that trembles low above them. With the light comes a warm breath that
runs along the line; each ribbon answers from the knot to the tip, the smoke of the two frying pans bends after it and
birds leave the church towers. A few seconds later another cloud, never the same length, cools everything again.
The cloud times are decided in tick with `rand_int`, so both players see the same sky.

Nothing is drawn in front of the fighters (`draw_front` is empty on purpose), so the hard light never washes them out.
The light version keeps every third ribbon, fewer tremble lines and glints, one smoke strand and three birds.

`bash kit.sh check weather_salvador`: GREEN. Frame time 1.4 ms here, where the example weather takes 0.25 ms.

## Films looked at

Three films (2 players), with contact sheets, single frames and crops of the ribbons and the pans.

1. First film: ribbons, birds, shafts and the warm-up read well, but the smoke of the pans was almost invisible on the
   bright awnings.
2. Thicker smoke with a grey shaded side: now visible, still faint.
3. Wider and denser smoke: thin white strands that rise and bend with the breath. It is smoke, not a cloud.

## Against BAR.md

- 3, where to look: the main event is the light coming back (about 1.8 s in the film and again after each cloud), and the
  ribbons answering it.
- 5, motion: each ribbon is five pieces whose angle is the wind of a moment ago, so a wave runs from knot to tip.
- 6, shadows: the ribbon line has its shadow on the stones only while the sun is out; the pans have a shadow.
- 7, late parts: the ribbon tips and the smoke arrive after the breath.
- 9, city: wish ribbons on a line, a clay stove with bean fritters in orange oil, the church towers, the warm stone.
- 12, the moment to show a friend: the shadow sliding off the street and the whole line of ribbons lifting.

## Weak points

- The smoke is still subtle; on the yellow awning it is easy to miss.
- The background already has painted ribbons on the same line; the drawn ones sit over them, so a careful eye sees two
  layers of ribbons when the camera is still.
- The pans are small (about 40 px) and sit behind the fighters; often one is hidden by a fighter.
- The light change is a gradient over the picture; it never darkens the fighters, but the cool phase is a little flat.
- The sounds were made by numbers and were not listened to.

## Next

Heat haze that bends the far houses, a vendor's sunshade that flaps with the breath, and ribbons that sometimes tangle.
