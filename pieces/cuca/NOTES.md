# Cuca (boss, Santos)

Made by Claude (AI).

The old witch of the lullaby on the quay of Santos, among the containers. Her look comes from the lullaby alone: a stooped
old caiman grandmother in a striped nightcap with a moon on its end, a cradle quilt for a shawl and a wooden ladle. Her iron
pot has three short legs and waddles after her like a dog. She is slow and big, and it is the floor that beats you: her
potions leave sticky puddles that hold the feet, and if you leave her in peace there are more and more of them.

Attacks: claw (two swipes, guard), tail (she folds down and turns round once with the tail on the floor, jump), potion (a
blob in an arc that becomes a puddle, step away), lullaby (she rocks the ladle like a baby and moonlight rolls along the
street and makes you heavy, guard or leave the lane), spit (phase 2: she raps the pot, it swells, jumps and coughs three
drops, step away) and boil (phase 3: the pot runs over, two of the three lanes fill and spout, one stays dry).

Weakness: after each brew she turns her back and stirs, and the pot glows hotter with each turn. Hit her or the pot while she
stirs and it blows up in her face: all puddles dry, and she sits black with soot for 125 ticks, taking double. If she
finishes stirring, she tastes the brew and the next one is stronger.

Defeat: the pot tips over, she shrinks in the steam, and a small lizard in a very big nightcap looks round and runs away
from the pot.

`bash kit.sh check cuca`: GREEN. The simple bot wins 13 of 24 alone (54 %) and 14 of 24 in pairs (58 %). Frame time
about 1.3 ms.

## Against BAR.md, honestly

1. Readable: yes. The pot waddling after her and the green puddles tell the story from the first seconds (0-2.4 s entrance).
2. Announced: every attack begins in her body (paw back, tail up, ladle in the pot, rocking) and has its red area for 30 to
   82 ticks. The stir is announced by her turning her back and the pot glowing.
3. One thing at a time: mostly. When both heroes stand on her, the three bodies make one knot around x 300.
4. Weight: the blow-up stops everything for 5 ticks, a normal hit for 3, and her warnings and the fist wait with her.
5. Motion: a heavy walk with the tail swinging against each step; the pot trots and lags behind.
6. Shadows and splashes: she, the pot, the drops and the lizard have shadows; puddles land, wobble and settle.
7. Late parts: the tail, the moon on the cap and the steam arrive after the body.
8. Silhouettes: long jaws, the tall cap and the pot read in black. The soot pose loses the quilt colours, on purpose.
9. City: the quay with its containers is the stage; she is the only folklore in it. Nothing else of Santos is drawn by the piece.
10. No plain shapes: the pot has legs and a face, puddles have a wobbling rim and bubbles.
11. The end is bigger than the beginning: phase 3 floods two lanes at a time; the defeat is a pot tipping and a tiny lizard.
12. The moment to show a friend: the pot blowing up in her face while she stirs (about 4.3 s in the film).

## Weak points

- She likes to stand close, so in two players the fight bunches up: heroes, her body and the pot overlap.
- I did not look closely at how well the one dry lane of the boil reads at a glance; it needs its own closeup.
- A hero slowed by the lullaby is shown only by three small moons over the head (4 to 10 px), easy to miss.
- The lizard at the end is small (about 70 px with the cap) and runs past the fighters on the floor.
- The sounds were made by numbers and nobody has listened to them yet.
- I looked at two films and their contact sheets; I did not play it with a keyboard.

## Next

A clearer dry lane in the boil, a visible weight on the feet after the lullaby (moonlight around the ankles), and a pot that
keeps more distance from her so the stir and the blow-up are easier to aim at.

## Poses for the artist

- **intro**: four heavy steps in from the right, the pot trots behind, jaws snap, 144 ticks
- **idle**: stooped, breathing, the ladle on the shoulder, loop
- **walk**: heavy, the tail swings against each step, 26 ticks a step
- **claw**: far paw back 24 ticks, swipe; near paw 16 ticks later, one step in
- **tail**: folds down 36 ticks with the tail upright, turns round once in 22
- **potion**: ladle dips behind her 16 ticks, over the head, lets go on 26
- **lullaby**: rocks the ladle like a baby, eyes shut, 52 ticks, then sings 64
- **spit**: raps the pot three times; the pot swells, jumps, coughs
- **stir**: back to the player, both paws on the ladle, round and round, 90 to 125 ticks
- **done**: tastes the brew and licks her lips, 24 ticks
- **singed**: blown on her tail, black with soot, only the eyes blink, 125 ticks
- **boil**: both arms high, stamps, 82 ticks, then throws them down
- **phase**: roars with the jaws wide open, cap standing up, 64 ticks
- **pot**: waddles; swells; jumps; tips over
- **defeat**: shrinks in steam, a small lizard in the big cap looks round and runs, 220 ticks

## Repairs (round 2)

- Potions after a freeze (`piece.gd` 347 to 349): a strike that lands is marked `landed`, and the test is `k.t >= warn` and not
  landed yet, so a blow that freezes her just as a potion arrives no longer eats its splash and puddle. Proof (script outside the
  repository, a real punch on her on each of the 8 ticks before a landing, first two potion throws, one and two players, 1 to 4
  potions in the air): one puddle for each potion in 8 of 8 runs, never two; before, 6 of 8 (a blow 1 or 2 ticks before the
  landing left no puddle at all).
- Pot blown up as she loses a third (`piece.gd` 42, 160 to 168, 292 to 296): if the third is lost while she sits in soot, the roar
  waits until the 125 dazed ticks are over, then comes in full. Proof (forced blow on the pot and on her body while she stirs, at
  both thirds, one and two players, 8 cases): before, 0 dazed ticks in all 8 (the roar took over at once); after, her dazed clock
  runs to 125 in all 8 (130 steps with the 5-tick freeze of the blast), then she roars. Filmed with both moments forced through the
  kit's stage (script outside the repository): the puddle comes 2 ticks after the frozen blow, and she sits black for the whole
  time, then roars.
