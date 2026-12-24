# Boitata (boss, Porto Alegre)

Made by Claude (AI).

The giant snake of fire comes in from the lagoon front of Porto Alegre at sunset: it runs in along the far side, turns at
the edge and comes back in front, drawing a ring round the street, then rears up, opens all the eyes along its body and
roars. The head never stops, and every one of the 44 joints passes exactly where the head has passed. Attacks: lunge of
the head down one lane, the sweep (it runs out of the picture and crosses the street as a wall to be jumped), embers
coughed at the sky that fall on marked spots, and from phase 2 the ring (it circles a hero and a column of fire goes up)
and the glare (every eye shuts but the great one, which turns white and fires a beam); phase 3 adds a burning figure of
eight over the whole floor. The fire turns blue joint by joint at each phase.
Weakness: only the head can be hurt, and after a lunge it lies chin on the floor, blinking, with the flames low. Blows
there count double; anywhere else they count half.
Defeat: the fire goes out from the tail to the head and every joint leaves fireflies that wind up into the sky.

`bash kit.sh check boitata`: GREEN. The bot wins 58 % alone and 67 % in pairs. Frame time 1.2 to 1.3 ms.

## Against BAR.md, honestly (seconds of the two player film)

1. Readable: yes, from the entrance (0-3 s): a snake of fire, a big head, and the head lying still after a lunge (4-6 s).
2. Announced: the neck pulls back in an S before a lunge, the head throws back before the embers, the great eye swells
   white before the glare (19-21 s).
3. One thing at a time: mostly. When the body coils round a hero, the coil and the hero overlap and the eye has to search.
4. Weight: a hit whips the head back, flashes it white and throws sparks; I added a 3 tick freeze of the head when no attack
   is running. On the floor the head bounces and the eyes squeeze shut, and the stun keeps its full length.
5. Motion: the body follows the head joint after joint and the flames lick backward. When the head stays put (stun, the
   start of the defeat) the joints bunch up and the seams between them show.
6. Shadows and light: the head has a shadow and the fire lights the floor under it; the joints have no shadows of their own.
7. Late parts: the flames trail the body.
8. Silhouettes: head, jaw and the row of eyes read well; the body is a tube of capsules and loses shape when it coils tight.
9. City: the gasworks chimney and the sunset over the Guaiba are the kit's background; orange to blue fire sits well on it.
10. No plain shapes: the joints are close to plain capsules with an eye each.
11. The end is bigger than the beginning: the blue fire of phase 3, then the whole snake going dark into a sky of fireflies.
12. The moment to show a friend: the fireflies rising off the dead snake joint by joint (45-48 s).

## Weak points

- Heroes standing inside a coil are partly hidden by the body.
- When the body bunches up, the seams between capsule joints are visible and it looks like a stack of sausages.
- The hit freeze made the fight longer and the bot win less, so I lowered its life (350 to 320 alone, 640 to 570 in pairs).
  The win rate moves a lot with small changes of life, so it is tuned to sit in the middle, not to a precise number.
- I looked at three two player films (one with the life lowered to see the defeat early; the final film shows the heroes winning);
  I did not film one player alone and did not play it with a keyboard.

## Repairs (round 2): the long absence

- The head now counts while it runs out for the sweep and while it crosses as a wall, whenever it is in reach (at half
  damage, as anywhere outside the stun); only the roar of a new phase still refuses blows (`boss_hurt`). Proof, by a script kept outside the repository (48 bot fights, 1 and 2 players):
  the longest time in which no blow can count (refused, out of the picture or flown up) is 65 ticks, 1.1 s, the roar of a phase
  (before: 299 ticks, 5.0 s, during the sweep). The head is out of reach for at most 57 ticks (0.95 s), while it runs outside the picture.

## Next

Joints that overlap with shared outlines instead of capsule ends, a body that keeps its spacing when the head stops,
shadows under the joints, and a ring that leaves the hero inside visible.

## Poses for the artist

intro, roam, lunge, stun, out, sweep, embers, ring, glare, eight, hurt, phase, defeat.
`poses()` in `piece.gd` says what the body does in each and for how many ticks.

## Repairs (round 2): the jump of the danger

- In the figure of eight the head now arrives on the warned place before the danger begins: in the last ticks of the warning
  it is drawn in, never faster than the 13 px of a lunge (`_eight`). Proof, by a script kept outside the repository (phase 3,
  head put at x 62 and x 898, three depths, still or swimming away): distance from the head to the warned place on the tick the
  eight begins to hurt, at most 0 px (before: up to 36 px, the danger leaping there in one tick); largest step of the danger in
  one tick 13.7 px (before 35.8). In 66 eights of 48 bot fights: 0 px (before up to 8 px). `check` GREEN: the bot wins 62 % alone, 67 % in pairs.

## Repairs (nice to have)

- The fire of the body behind the neck burns low while the body cannot hurt, and in full only in the sweep, the one attack where the body itself is the danger (lines 56 and 150 to 169 unchanged; new `_harm()` next to `_light`, used once in `_body` for the licks of joints 6 and after): flames 60 % as long outside the sweep, rising to 100 % in the first 20 ticks of the wall and falling back in the 20 ticks after its danger ends (tick 165). Head, neck, skin, eyes and the glow on the floor are unchanged, so the stun (skin grey, eyes blinking, chin down) still reads as the weak moment. Proof: one picture, roaming and the wall side by side, before and after (sweep forced as the first attack for that film only).
