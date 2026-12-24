# Mula sem Cabeca (boss, Salvador)

Made by Claude (AI).

A headless mule with a real four-beat gallop, and a fire where the head should be. The fire takes the shape of the head she
lost (muzzle, eyes, ears, mane), so it can show her mood: it leans back at speed, swells when she is angry, is swallowed
before the breath, and shrinks to a candle when she is spent.

Attacks: gallop along a lane, rear kick (she turns her back first), stomp with a ring of sparks, fire breath, burning hoof
marks (phase 2), and a gallop there and back (phase 3).

Weakness: a gallop that hits nobody ends in a long skid. The fire goes low, the iron bridle hangs in the open and shines,
and for 170 ticks every hit counts double. A gallop that hits somebody gives no such rest.

Defeat: the bridle cracks and falls, the fire goes out in one breath, and behind the smoke is a calm mule with a head.

`bash kit.sh check mula`: GREEN. The simple bot wins 14 of 24 alone (58 %) and 12 of 24 in pairs (50 %), about 70 s.

## Against BAR.md, honestly

- Good: the gallop gathers, pushes, flies and lands; each attack begins in the body; the end is the moment to show a friend.
- Good: three ticks of hit stop while she trots or rests. In the middle of an attack there is a flash and a lean, no stop.
- Weak: she likes to stand close, so her fire head often covers the fighters, or they cover her chest.
- Weak: when she turns, the drawing is squeezed for a few ticks instead of showing a front view.
- Weak: near the sides of the screen, the head goes out of the picture during the rear kick and the skid.
- Weak: the coat is dark and quite flat; the fire carries most of the beauty.
- Weak: in the defeat she stands where the last blow landed, so the new head is shown on top of the fighters (about 60 s in the film).
- The sounds were made by numbers and nobody has listened to them yet.
- I looked at the film and its contact sheets; I did not play it with a keyboard.
- `step()` is extended only to add sounds to the entrance and the defeat, because the kit does not call `boss_tick()` there.

## Repairs (round 2): the bridle

- The iron bridle now shines only when she is tired (winded); before the breath it stays grey iron. The breath has a sign of
  its own: tongues of fire in front of her are sucked into the small flame, and a hot lump swells down the neck (`_swallow`).
  Proof: the two moments side by side in one picture, before and after (tired on the left, the breath being drawn in on the
  right; frames of the film at 8.1 s and 17.2 s). Before, both showed the same shining bridle; now nobody would mix them up.

## Next

A drawn front view for the turn, more light of the fire on the coat, and people of the market who duck when she passes.

## Poses for the artist

- **intro**: gallops in with one ember, skids, rears, the fire bursts open, 145 ticks
- **trot**: diagonal pairs of legs, neck nodding, loop of 40 ticks
- **paw**: neck low and forward, rump high, near front hoof scrapes three times, 46 ticks
- **gallop**: gather, push with the hind legs, fly, land on the front legs, loop of 22 ticks
- **brake**: sits on the hind legs, front legs stiff and far ahead, long skid, 26 ticks
- **winded**: legs apart, neck hanging, ribs heaving, fire like a candle, bridle in the open, 170 ticks
- **proud**: head flame high, tosses the neck, 34 ticks
- **kick**: back to the enemy, hind legs gather 32 ticks, lash straight back, settle
- **stomp**: rears for 34 ticks, front hooves fold, drops in 6
- **breath**: neck high, fire sucked in 42 ticks, then thrown forward 34 ticks
- **spin**: turns on the hind legs at the edge, front legs in the air, 38 ticks
- **hurt**: leans away, fire blown back, 7 ticks
- **phase**: rears and stands, the fire doubles, 64 ticks
- **defeat**: bridle falls, fire goes out in smoke, a real head, she shakes it and walks away, 250 ticks
