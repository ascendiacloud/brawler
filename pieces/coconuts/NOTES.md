# Coconuts

Bonus stage for the sea front of Fortaleza, one or two players, about 29 to 31 seconds with the cheer.

- 0-7 s: one stem trembles and creaks, then lets go. The shadow grows and a ring closes where the nut will land.
- 7-18 s: the wind bends the palms, blows petals and carries the nuts to one side, then to the other. Golden ones pay five times.
- 18-22 s: the crowns shake and it rains coconuts.
- 22 s to the end: the mother coconut bends the palm, falls, and is opened by blows. A fountain, a rainbow, a cheer.

Points: 100 for a hit, 200 with a jump kick, five times for a golden one. The chain adds one to the multiplier every four nuts, up to
x5; it is shared by both players and a miss ends it. The mother nut pays 200 a blow and 1000 to each player when she opens.

How it is made:

- The background has two painted palms, and they cannot move. The piece lays a soft patch of sky and sea over them and draws its own
  palms: a trunk on a spring, and leaves that follow the trunk late.
- All the nuts are listed at the start, one chain for each player. The time between two landings is never less than the walk between
  them plus a swing, so each nut can be reached by a player who keeps to his own chain.
- A hit nut stops for 3 ticks (a golden one 5), then two halves and the water fly. All of that is computed from the age of the hit.
- The music is a soft baiao: triangle, zabumba and stick.

## Shared drawings

From `art/props/beach/`, through `Kit.Art.put`; only the drawing changed, no rule, time or size:

- `coconut_bunch`: the bunch in each crown (`_bunch`). It shakes, turned by the transform, while one of its nuts works loose.
- `coconut`, `coconut_gold`: every whole nut (`_nut`): the one that works loose, the falling ones (they turn around the middle
  of the nut), the one held on the fist, the mother nut and its hanging start.
- `coconut_cracked`: a nut that hit the street and nobody drank (`_fallen`).
- `coconut_open`: the first 5 ticks of a split (`_split`), then the two halves made by code fly apart. The halves are now green
  like the drawings.

Kept by code, because the drawing says less:

- The bunch is one fixed picture, so it cannot show which nut will drop: that nut is still drawn alone in front, on its stem that
  stretches, with the white marks. A slot that has dropped its nut no longer shows empty.
- There is no golden `coconut_open` and no golden `coconut_cracked`: a golden nut opens straight into the halves made by code, and a
  golden nut on the street keeps the crack drawn by code.
- The mother nut uses `coconut_gold` and not `coconut` as the card says: she was always golden, and her two halves are golden.
- The white light of a hit stays as a white disc over the drawing, since a tint cannot make a green drawing white.

## Weak points

- The patch over the painted palms belongs to this exact background. If the picture of Fortaleza changes, the patch must change too.
- The bunch is partly hidden by the front leaves, and the trembling nut is easier to notice by its white marks than by its movement.
- The fountain goes up as one thick column with a cartoon crown; it could break up more on the way.
- With two players the rain has many numbers, halves and drops on the screen at once.
- If nobody opens the mother nut in time, the cheer comes without the fountain.
- The bot misses some nuts and is sometimes hit on the head: it does not look up.
- The sounds were made by numbers and not judged by ear. Nobody has played it with a keyboard yet.

## Next

Bigger bunches, a second kind of split for the jump kick, and a small ending for a mother nut that stays closed.

## Repairs (round 2)

- With two players, one nut in each group of five now falls from the other palm (`piece.gd` 106), as the comment says. No crossing is planned
  later than 270 ticks before the rain, so nobody walks across while it rains, and the rain falls on each player's own palm again.
  Proof (script outside the repository, `start()` only): seed 7 (the film) lists player 1 with 7 nuts on palm 0 and 1 on palm 1, player 2 with
  1 on palm 0 and 9 on palm 1; over seeds 1 to 60 both players have nuts on both palms in 60 of 60 (before: 0 of 60). The longest crossing
  walk is 192.5 ticks and every walk of more than 84 px still has at least 29 ticks of room before its nut lands (the same as before).
  The two long walks cost each player about 4 nuts: 18.7 per player on average instead of 22.5. In the film the two pass through each
  other for a moment, around second 10.4.

## Repairs (nice to have)

- Everybody cheered the same when the mother nut got away (`piece.gd` 141 to 148): now `_end(SHRUG)` stops the play at the same tick, both make a small shrug for 46 ticks (`_shrug`, drawn like `Hero.draw` with the shoulders up, the head a little sunk, the hands out), then the cheer and the drink as before. When the mother nut is opened nothing changed. Proof, 30 seeds each: bots 1p and 2p open it 30/30 and cheer 0 ticks after the end, as before; idle players (it always gets away) cheered after 0 ticks, now after 46, and all heroes still cheer at the end (30/30, 60/60).
