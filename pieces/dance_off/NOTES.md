# dance_off: Dance-off

A party game for two under the arches of Lapa, in Rio. Two dancers stand in a circle of friends who clap the beat.

- **Buttons.** Punch = the point (arm to the sky), Kick = the high kick, Jump = the star jump, Guard = the samba low
  (hips down, rolling). Each move has its own colour, sound and a little dancer that shows it on a tile.
- **The clock.** The circle claps on every beat. On each clap all the hands meet with a small white flash, a ring runs
  out over the street, and on the tile of the beat a ring closes from twice its size. When it closes, dance.
- **A round.** A dancer makes three moves (three tiles). The other gives them back (three blank tiles: remember them) and
  adds one of their own (a star tile). The first one then gives back all four. Then the roles turn. Four rounds, each a
  little faster (26, 25, 23 and 22 ticks per clap), and two more friends walk into the circle at each round.
- **Points.** Each move given back on the clap (7 ticks to each side) and right: +100. A move of your own that the other
  one misses: +200 to you. A wrong or late move becomes a new dance (the chicken, the windmill or jelly knees), shown in
  pink on its tile. If the inventor misses their own beat, they stumble into a random move, late, and that move goes on.
- **The laugh.** On the clap after a turn with a miss, the dancer does the new dance again with a wink and a sparkle on
  the grin, as if he meant it, and the whole circle copies him. A turn with no miss: the circle jumps.
- **The end.** A samba whistle. The winner leaps into a split, lands in the point, and the whole circle points at them
  under confetti; the loser slides back and sits on the street, sulking, giving a slow clap. A tie: both leap, back to back.
- **Alone.** The second dancer is the piece's own: it picks each move when its beat comes, with `rand_int` in `tick`,
  off by up to 6 ticks, sometimes 12 to 15 (a miss), and wrong on 13 % of the moves it gives back (a little more each
  round). Its points go to `s.rival`.
- `bot(p)` plays either side from `Kit.noise`: on the clap give or take 5 ticks, each side with its own sloppiness
  (7 to 16 %), late or wrong now and then.

Everything is drawn by code: the dancers have their own body (eight key poses, the hips lead, the chest a tick later,
the arms two, the head three, overshoot and a hold of 13 ticks), and the circle has a cheaper body made of round lines.
No shared drawings are used; none of the props fitted people dancing.

## The bar, from the film of two players

1. Readable: yes. At 1.0 s three tiles appear with a ring closing on the first; at 1.5 s the kick lands when it closes.
2. Announced: every move has one beat of closing ring before it, and the clap ring on the street keeps the tempo.
3. Where to look: the dancer on the floor steps in and stands in a warm light; the far side of the circle is in shade.
4. Weight: the pose snaps in with an overshoot and holds, a burst in the move's colour flies off the limb, the tile pops,
   the sound is on the same tick. There is no freeze of 2 to 5 ticks: the beat must not stop.
5. Easing: every passage is staggered and eased; between moves the hip pumps on each clap and a foot taps the off beat.
6. Shadows on all bodies; the star jump lifts the shadow and lands in two puffs of dust. The circle does not squash.
7. Loose parts: the head band of the first dancer and the pony tail of the second follow the head 5 ticks late.
8. Silhouettes: ink outline, three tones on the dancers. The circle is simpler, to keep the frame time down.
9. Rio: the Lapa arches behind, straw hats and hibiscus in the circle, an agogo bell for the count, a samba whistle at
   the end, clothes in the colours of the bougainvillea, the tram and the walls.
10. The tiles are a game sign, not a thing; the confetti is paper. Nothing else stands in for a real thing.
11. The end is bigger: split leap, the whole circle pointing, confetti, against three claps at the start.
12. The moment to show a friend: 12.7 to 13.3 s, the dancer who just missed does his windmill again with a wink, and the
    whole circle windmills with him.

## Weak points, and what I would do next

- I have not played it with a keyboard, nor listened to the sounds. Only the bot and the films judged it.
- The circle is drawn with simple round lines and stands in a horseshoe seen from the side; at the back its people pass
  behind the dancers' outlines. A real circle seen from above, or drawn people of the game, would read better.
- The blank tiles make it a memory game. A child may find four blank tiles at 22 ticks per clap hard; the window is
  generous (7 ticks) but I could not test it with a child. If it is too hard, show the moves faintly on the tiles.
- The circle copies a new dance on the clap after the turn, not at the moment of the miss: the turn goes on, and two
  things at once were hard to read.
- After the landing, the ending holds the point with a sway for about a second and a half: it could use one more beat
  of action (the circle lifting the winner, for example).
- Frame time here: about 2 to 2.5 ms in 95 of 100 frames, mostly the 20 people of the circle.
