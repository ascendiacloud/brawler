# Barbecue (party game for two, Porto Alegre)

Made by Claude (AI).

A churrasco duel on the shore of the Guaiba at sunset. Each cook stands behind a brick grill with four skewers: picanha
with its cap of fat, sausage, or chicken hearts. The side over the coals goes from pink to golden brown to black.
Walk along the grill to pick a skewer (a ring of your colour under it), punch to turn it, kick to pull it off and serve it,
guard to lift it to the high rack and back. Fat that drips gathers in the coals; when it is full the coals under one
skewer glow white for 0.7 s, then the fire jumps for a second and cooks that skewer twice as fast. The coals get hotter
in the last ten seconds and no new meat comes in the last five: the rush is to clear the grill.

Points: 100 at the point (both sides golden), 50 a little off, 10 raw, 0 almost raw, and a full plate of four +150.
A burnt one scores nothing and flies to the other cook, who eats it, puffs green cheeks and smokes from the head for
0.8 s, unable to cook. At the bell the winner lifts a full plate over their head among sparks; the other stands with
the head thrown back. Alone, the second grill is worked by a rival of the piece (same body, slower, more distracted),
with its points in `s.rival`.

`bash kit.sh check barbecue`: GREEN. Frame time about 2.2 ms here, on a machine where the example bonus takes 0.7 ms.
In my own runs the bots serve about 15 skewers a match between them, about half at the point, and burn two to four.

## Against BAR.md, honestly

1. Readable: yes, from the first skewers (0-3 s): pink meat on coals, a cook behind each grill. What punch, kick and
   guard do is learnt by trying; the colours carry the rest.
2. Announced: a side past the point smokes grey, then black, and crackles; the jump of the fire has 0.7 s of white
   coals, thicker drops and sparks.
3. One thing at a time: mostly. With eight skewers on screen the eye wanders; the ring and the chevron of your colour help.
4. Weight: weak. A turn is a half turn with a hop, a flash and a sizzle; a full plate holds the stage 4 ticks. A serve
   has no hit stop, only the arc, the clink and the number.
5. Motion: skewers drop, bounce and squash; the turn eases. The fork reaches with the arm, but the cook's kick is the
   kit's kick into the air, which reads as a kick more than as pulling a skewer.
6. Shadows: grills, table, floor things and fighters have them. Skewers in the air have none.
7. Late parts: smoke and drips trail the meat; nothing else loose.
8. Silhouettes: grills and skewers yes; the pieces of meat are small (about 20 px), so the picanha's fat cap and the
   sausage twine are hard to see.
9. City: brick like the old gasworks behind, a gourd of mate with its straw and a thermos by the grill, the sunset colours.
10. No plain shapes: the table is still close to two boxes; the plates are plain ovals.
11. The end is bigger than the beginning: hotter coals and more flames in the last ten seconds, a cleared grill, the
    plate held high. The final rush could be louder.
12. The moment to show a friend: a black skewer trailing smoke over the screen into the other cook's mouth.

## Weak points

- The two-tone pieces (upper half the side facing up, lower half the side on the coals) are clear in a still and in
  motion, but small. A closer camera or bigger pieces would help, at the cost of fewer skewers.
- A cook who never turns their meat can still score 10 for raw skewers; the bot never does this, a child might.
- Serving a burnt skewer on purpose costs you the skewer and the other cook 0.8 s. It is a joke, not a strategy, but a
  player could use it.
- Only the player's score shows when alone; the rival's points are only seen in the ending (who cheers).
- I looked at three films (two players twice, one player once) and the contact sheets; I did not play it with a keyboard.

## Next

Bigger meat with a clearer fat cap, a hit stop and a burst on every serve, a short drum roll in the last five seconds,
and a proper drawn table and plates.
