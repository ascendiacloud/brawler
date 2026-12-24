# Confetti (weather_rio)

Made by Claude (AI).

Paper falls on the arches. Every piece turns: a bright side, a thin edge, a dark side, and a flash when it faces the sun.
It lands flat, lies a while and fades.
Streamers are thrown from above, from one side: the roll flies ahead in a long arc, the ribbon opens behind it in curls,
sinks to the floor and stays there for about five seconds.
Every seven to ten seconds a fuse spits below the edge of the screen and half a second later two cannons fire: a fast fan
of paper, then a slow rain of it. The paper already in the air jumps with the shot.
Shots and streamers are decided in tick with `rand_int` and `rand_float`; pieces have places in the street, so they stay
where they fell when the camera walks.

`bash kit.sh check weather_rio`: GREEN. Frame time 1.5 ms here, where the example weather takes 0.25 ms.

## Films looked at

Three films (2 players), with contact sheets and single frames.

1. First film: the streamers fell almost straight down and their tails stayed at the top edge, so they read as ropes
   hanging from the sky. The purple veil over the wall ended in a hard line at the balustrade.
2. Streamers thrown much further sideways (280 to 430 px), so each one draws an arc; the veil now fades into the street.
3. The cannon smoke was a cluster of plain pale circles at the bottom; now smaller, uneven puffs, tinted to the street.

## Against BAR.md

- 2, announced: the fuse spits for half a second before every bang.
- 5, motion: paper slides while flat and drops while edge on; the cannon fan slows down in the air before it rains.
- 6, floor: paper lands flat and lies there; streamers settle in curls with a shadow under the roll.
- 9, city: the arches, the yellow tram, carnival colours.
- 11 and 12: the slow rain of paper after the double bang (about 3.0 s in the film) is the moment to show.

## Weak points

- The cannons fire from below the bottom edge, 750 px apart in the street, so sometimes the bang itself is just outside
  the picture; the paper always comes in.
- The paper of the main layer is all drawn behind the fighters, also pieces that land nearer the camera.
- A streamer in the air can pass behind a fighter's body; it is behind, never in front, but it can look like it crosses.
- In the light version the streamers have no ink outline and look thin.
- The sounds were made by numbers and were not listened to.

## Next

Streamers that catch on the arches and hang, and paper that the fighters' feet kick up.

## Repairs (round 2)

- Streamers that vanished in sight (`piece.gd` 155, with 11 and 36): `SIDE` is now 470, more than the longest flight (430 px, line 36) with its curl, roll and shadow. A streamer wraps around the street SIDE px out on the side it comes from (`_place(x, way)`), so it never wraps where it can be seen; it is left out only when all of it, flight and all, is outside the picture. The paper and the cannons keep their old wrap (270 px on each side), so they are unchanged. ROAD stays 1500: wrapping on the far side of each streamer's flight needs 960 + 470 + a little, which fits; a wrap of 470 on both sides at once would not. Proof: one lying streamer of 430 px, rendered alone on black, view_x scrolled 2 px a frame from -600 to 2600 and back, for a streamer thrown to the right and one thrown to the left. Before: in every pass the streamer vanished or popped in twice with 185 columns visible at once. After: 0 such jumps; it always enters and leaves by the edge, 1 to 5 columns at a time.
- Seen, not changed (not on the card): the paper of a cannon flies up to about 310 px sideways from its mouth, a little more than the 270 px of its wrap, so a few pieces at the very edge (up to about 40 px) could still pop when the camera walks.
