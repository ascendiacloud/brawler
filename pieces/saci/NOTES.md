# Saci (boss, Rio)

Made by Claude (AI).

The one-legged prankster with the red cap and the pipe, under the arches of Rio. He arrives inside a dust devil full of
leaves, drops out of it on his one leg, tips the cap and blows a smoke ring. He never walks: every move is a hop that
crouches, flies and lands. Attacks: spin kick on one leg, a wandering dust devil, the cap throw (it goes out low and comes
back), and from phase 2 the fake (two devils, only the one with the red tip is him) and a slow cloud of pipe smoke; phase 3
adds a storm of three devils across three lanes. After each trick he thumbs his nose and laughs, which is the moment to hit.
Weakness: while the cap flies he is bareheaded and hides his hair with his hands. Hit him then and the cap falls to the
floor: he cannot vanish, he hops after it in panic and every blow counts double until he wears it again.
Defeat: the last blow knocks him clear of the heroes, the cap flies off, he sits and sulks with crossed arms, and a small
green bottle hops in from the side away from the heroes, drinks him up, corks itself and hops away with two eyes inside.

`bash kit.sh check saci`: GREEN. The bot wins 62 % alone and 58 % in pairs. Frame time 0.5 to 0.9 ms.

## Against BAR.md, honestly (seconds of the two player film)

1. Readable: yes. A small figure with a big red cap, hopping on one leg, is clearly the one to hit (0-3 s).
2. Announced: every attack shows in his body for 30 to 54 ticks: the coil before the kick, the finger stirring the air, the
   cap wound behind, the chest swelling for the smoke. The cap on the floor and his hands on his head are seen at 10.7 s.
3. One thing at a time: mostly. In phase 3 three devils, two heroes and him crowd the street (69-71 s).
4. Weight: a hit flashes him white, he leans away, the cap swings late and there is a star burst; a 4 tick freeze when no
   attack is running. Landings squash and raise dust. His blows on the heroes have no freeze of their own.
5. Motion: hops wind up, fly and settle; the devils sway in ribbons. The vanish is quick and a little abrupt.
6. Shadows: he, the devils, the cap, the smoke and the bottle have them.
7. Late parts: the cap tip and the leaves arrive after the body; the smoke trails.
8. Silhouettes: the cap and the one leg read well. He is shorter than the heroes (165 px against 182), so a hero standing in
   front of him hides most of him at close range.
9. City: it is the kit's Rio street; the green shorts and the gold rope belt pick up the colours of the arches and the tram.
10. No plain shapes: the smoke is a stack of round lobes with tones and curls, still close to circles.
11. The end is bigger than the beginning: phase 3's storm and the bottle that drinks him up are the biggest moments.
12. The moment to show a friend: the bottle hopping in, gulping him and corking itself (71-74 s).

## Weak points

- He is small, and when both heroes stand on him he is hard to see. A wider idle distance would help, at the cost of pace.
- The smoke cloud is round lobes; it reads as smoke but not as pipe smoke with curling wisps.
- The two player win rate was 79 %, right on the limit; I raised his life in pairs from 635 to 660 and it is 58 % now.
- I looked at three two player films and their contact sheets; I did not film one player alone and did not play it with a keyboard.

## Next

A cleaner vanish with a few frames of spinning ribbons, wispier pipe smoke, a short freeze when his blows land, and a
cheekier taunt that holds a beat longer.

## Poses for the artist

intro, idle, hop, kick, whirl, cap, bare, wear, smoke, vanish, fake, dizzy, storm, taunt, phase, hurt, defeat.
`poses()` in `piece.gd` says what the body does in each and for how many ticks.
