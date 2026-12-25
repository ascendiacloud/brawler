# Soapbox race

Made by Claude (AI).

A bathtub against a wine barrel down a steep street, to the lake. UP and DOWN change lane, GUARD or RIGHT crouch (faster, but slow to
steer and no hop), JUMP hops, LEFT brakes. Coins 50, bumping the other from behind 300, first over the line 500 (more if needed to stay in front), second 200.

Two choices about the card:
- Distance gives no points of its own. It pays through the 500 for the first over the line, so the stage score stays easy to read.
- The cart behind is pulled along a little, and never falls out of the picture. The start cannot decide the race.

## Measured

- 60 matches with the bots: 30 to 30 with two players; alone, the bot wins 26 and the rival 34. Standing still never won (0 of 30).
- Films were watched as contact sheets and one closeup. The sounds were never listened to, and nobody has played it by hand.

## Against BAR.md, honestly

- Good: far roofs, houses, street and crowd run at four paces; the next part to fall rattles first; every bump has arrows before it.
- Good: the moment to show a friend is the last ramp, about second 21, both in the air over the line with the carts coming apart.
- Weak: when both carts share a lane they cover each other, and the one behind is hard to read for a moment.
- Weak: a driver who crouches is mostly hidden by the tub or the barrel.
- Weak: the crowd is one figure in four colours, and the grass under it is flat.

## Repairs (round 2)

- The first cart over the line wins, always (`_won`, from `place`). The prize at the line settles the points: the first gets 500, or more if
  that is what it takes to end in front; the second gets 200, or less if the first already landed and 200 would pass him. Both leaving the
  ramp on the same tick: the one further ahead is first; level, both are first and both cheer, and no wheel drops on anyone.
- Proof (script outside the repository): 60 matches of two bots, seeds 1 to 60: place 1 stands and jumps and has the higher score in 60 of 60
  (before: 46 of 60, the worst a first cart 1950 points behind). Alone against the rival, seeds 1 to 60: 60 of 60 (before: 43). Smallest lead
  of place 1 after the repair: 50. One forced dead heat (both level at the same speed in lanes 0 and 2): both leave on tick 1327, places 1 and 1,
  two cheering drivers, no bonk (before: places 1 and 2 by the order of the loop, and the one placed second won on points).

## Next

Different people in the crowd, a second kind of house, a dog that runs beside the carts, and a street that bends before the lake.

## Repairs (nice to have)

- A second change of lane pressed during the first is kept (`piece.gd` 174 to 186, with `queue` in `start()`): a press of UP or DOWN while the cart is still turning is remembered and done on the first tick the cart is free; a spin forgets it. Proof, script outside the repository, DOWN pressed twice from the top lane, the second press 2, 4, 6 or 8 ticks after the first, 10 seeds each: before, the cart ended in the middle lane 40 of 40 times; after, in the bottom lane 38 of 40. The 2 left are one seed where the second press fell in the freeze of a hit, when the piece reads no buttons at all (as before).
