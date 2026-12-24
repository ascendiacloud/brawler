# The tram is coming (bonus, Porto Alegre)

Made by Claude (AI).

An old tram line runs along the lake by the gasworks chimney, and the rails are full of junk. A faint light and a far bell
come from the right; the beam on the rails grows longer and whiter all along, the pebbles jump higher and the bell comes
closer. Barrels and tyres take one good kick and roll off, bowling over what they meet; the orange cart spills oranges.
At the first tremor the sofa and the fridge hop from the pavement onto the rails; at the second, the piano, which takes
shoulders: walk against it, and two push four times as well as one. Near the end the heroes leap aside by themselves.
With a clear line the tram goes by at full speed and its wind blows leaves past everybody (+1000). If something is left
it brakes with sparks and stops a hand away from it. Nobody is ever run over.

Points: 100 a barrel or tyre, 200 the cart or the fridge, 300 the sofa, 500 the piano, 100 for every second left when the
line is clear, 1000 for a full-speed pass.

`bash kit.sh check tram`: GREEN. The bot scores 3100; standing still scores 0. Frame time about 0.8 ms.

## What I changed

The first film had about five seconds with nothing to do (2.7 to 7.8 s): the light junk was gone and the next things
waited for a fixed tremor. Now each tremor comes 45 ticks after the line is clear, but not before 4 s (first) and 10 s
(second), and never later than before (7.8 s and 15.8 s). The rest of the code is as I found it.

## Against BAR.md, honestly (seconds from the two-player film)

1. Readable: yes, 0-2 s: junk on the rails, a light at the edge, a bell; the first kick shows the rest. Where "off the
   line" ends is not drawn, it is learnt by trying.
2. Announced: each tremor shakes the screen and the things on the pavement rattle for almost a second before they hop on.
3. One thing at a time: yes, mostly one or two things on the rails.
4. Weight: 3 ticks of stillness, a white flash, the thing jumps, lands and squashes.
5. Motion: barrels and tyres roll, the wire swings, things land and settle.
6. Shadows: things and fighters have them; landings raise dust.
7. Late parts: oranges, the sofa's cloth, the piano lid arrive after the body.
8. Silhouettes: sofa, fridge, piano, cart and tyres read in black.
9. City: the gasworks chimney and the lake at sunset, an old green tram with a trolley pole.
10. No plain shapes: the fridges are still close to rounded boxes.
11. The end is bigger than the beginning: the tram at full speed with its passengers, or the sparks of the brake.
12. The moment to show a friend: about 23.7 to 25 s, the tram goes by at full speed and the "1000" rises.

## Weak points

- After the light junk is gone there is still about a second of waiting before the first tremor, and once the piano is
  off the line the heroes wait a few seconds for the tram with only the bell and the light growing.
- Pushing the piano with a shoulder looks a bit like leaning on it; the effort could show more.
- The heroes leap aside by themselves, so the last seconds are watched, not played.
- The wind of the tram is only leaves and a lean; it could be stronger.
- I looked at four films (two players three times, one player once) and the contact sheets; I did not play it with a keyboard.

## Next

A drawn edge of the safe pavement, more strain in the piano push, and a stronger gust when the tram goes by.

## The shared drawings (props_south)

- A standing barrel is `barrel`, 48 px wide and 62 tall like the rule. A barrel that rolls on its side keeps the old round lid
  that turns: the drawing is seen from the side and cannot show the roll. `barrel_broken` is not used, because no barrel
  breaks in this game, and a broken one would say something false.
- The cart is `orange_cart`, its box as wide as the rule; its big wheel turns by code on top. The drawing's heap of oranges
  is always full: the oranges that fly off on a hit still show what is lost, but the heap no longer shrinks.
- The sofa is `sofa`, 132 px wide like the rule; its back still bounces on a hit.
- The oranges that fly are `orange`, turned as they roll.
- The tyre, the fridge, the piano and the tram stay by code, as the card asks.
- Rules untouched: the bot scores 3100, as before the change.
## Repairs (nice to have)

- One more wave for the fast ones (`piece.gd` 17 to 19, 47 to 60, 113 to 125, 137): two light things (four with two players) wait on the pavement from the start; if the line is clear before 16 s, a third, small tremor brings them onto the rails, and the tram is only decided after they are off too. A slower line never calls them. Proof, script outside the repository, 30 seeds, the longest time with nothing on the rails before the tram: with everything of the first three waves taken off at 14 s (a player much faster than the bot) 4.8 s before, 1.7 s after, with one and two players; the piece's own bots clear after 16 s and play exactly as before (1.7 s and 3.0 s).
## Repairs (round 2)

- The freeze of a blow no longer skips a tremor (`piece.gd` 76 to 79): during the hold the clock waits (`s.t -= 1`), and
  `s.arrive += 1` is gone, so the tram does not get the pause twice. Proof, a freeze beginning 1 to 8 ticks before each of
  the two tremors (the tick read live from `s.next`), sound and shake counted, 1 and 2 players: with a 9-tick freeze, lost in
  16 of 16 runs before, 0 of 16 after (each player count); with the piece's own 3-tick freeze, 4 of 16 before (offsets 1 and 2),
  0 of 16 after. An extra 30-tick freeze delays the tram by exactly 30 steps, not 60. `check` GREEN, 26.4 / 26.7 s.
