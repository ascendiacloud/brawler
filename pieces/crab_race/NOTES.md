# Crab race (party game for two, Fortaleza)

Made by Claude (AI).

Two giant crabs, one blue (a guaiamum) and one red, run sideways along the beach of Fortaleza: there, back, and there again,
three lengths of the screen. A crab never turns round, only its rider does. PUNCH and KICK in turn, one for each claw: the claw
that is up is the one to tap, and a ring round it closes on the right moment. A steady beat of about five taps a second runs
fastest; mashing ties the legs in a knot and the crab trips. UP and DOWN change lane.

Every few seconds the water draws back and a wave climbs the low lane: whoever stays there is lifted and carried backwards,
and the wave leaves shells. A shell is a short burst: jets of sand, the rider flat in the wind. On the way back a seagull
lands in front of each crab; the crab stops, stands tall and threatens it while the rider begs, and four good taps snap the
claws and send the gull off (it leaves by itself after a while too). In the last length the one behind feels the wind in the
back, so the two come together at the ribbon. At the end the winner's crab dances with its claws up, and the loser's crab
walks off with its rider held up by the seat of the shorts.

Points: one per 10 px run, 200 for the first over the line, 100 for the second. Alone, the second crab is a rival of the
piece (same body, a human rhythm that is sometimes too eager), with its points in `s.rival`.

`bash kit.sh check crab_race`: GREEN. Frame time about 1.1 to 1.3 ms.

## This pass

- The two crabs used to run almost on top of each other for most of the race: the automatic players wanted lanes only 26 px
  apart and the "two crabs do not fit in one lane" push was weak. The bots now keep to their own lanes (high and low) and the
  push is stronger and starts sooner. They still overlap where they meet, see below.

## Against BAR.md, honestly

1. Readable: yes from the count: two crabs, two riders, a ribbon post. The rings on the claws say which button.
2. Announced: the water draws back for almost a second before the wave climbs; the gull flies in before it lands.
3. One thing at a time: not always. Two crabs with their rings, the shells, the wave and the gull can all be on screen at once.
4. Weight: a trip folds the legs and drops the rider; a wave lifts the whole crab. The snap that sends the gull off is small.
5. Motion: eight legs take turns, the eyes on their stalks arrive late, the rider bobs on springs.
6. Shadows: crabs, gulls and posts have them.
7. Late parts: eye stalks and the rider's head trail the body.
8. Silhouettes: blue against red reads; where the crabs overlap, the back rider is half hidden.
9. City: the beach front of Fortaleza at sunset, a jangada sail, the promenade rail and its tiles, the towers behind.
10. No plain shapes: the shells on the sand are small and simple.
11. The end is bigger than the beginning: the pull together makes the last length close; the dance and the dangling rider.
12. The moment to show a friend: the crab standing tall to threaten the gull while its rider begs, about second 9.

## Weak points

- The screen has room for two lanes 70 px apart and a crab is taller than that, so when the two are side by side the one in
  front covers the rider of the one behind. Less than before this pass, still there.
- The rings round the claws are needed to learn the beat but they cover the claws they point at.
- The pull together in the last length means a big lead counts for less near the end. That is what the card asks; a player
  who led all the way may find it unfair.
- I looked at the films and contact sheets; I did not play it with a keyboard and did not listen to the sounds.

## Next

A closer camera or smaller crabs so two lanes really fit, a bigger burst of sand and a hit stop on the gull's snap, and a few
kinds of shell.
