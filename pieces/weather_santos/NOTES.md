# Storm (weather_santos)

Made by Claude (AI).

Far threads of rain over the harbour, middle drops that each have a place on the floor and break there (a crown of beads
on the stone, wide rings in a puddle), and a few long streaks near the eye. The rain grows and rests, decided in tick.
A cloud glows, the bolt grows down with its branches, one soft light follows six ticks later, the puddles shine last and
the thunder comes about a second after the bolt.
Safety, from the code: one flash for each bolt, at most 27 % of a pale violet over the picture, at least 270 ticks
(4.5 s) between bolts.

`bash kit.sh check weather_santos`: GREEN. Frame time 0.8 ms here, where the example weather takes 0.25 ms.

## Films looked at

Three films (2 players), with contact sheets and single frames.

1. First film: the rain, rings and bolt read well. The puddles were flat lavender ovals, and in the flash they turned
   almost white, like holes in the street.
2. Puddles now shaded: the far side holds the violet of the sky, the near side the dark street; in the flash they only
   brighten.
3. The orange of the horizon in the water was three straight sticks; now three broken lines that drift apart and close
   again, and glow more in the flash.

## Against BAR.md

- 2, announced: the cloud glows for 16 ticks before each bolt; the thunder comes last.
- 6, floor: every middle drop breaks on its own spot, with a crown on stone or rings in a puddle.
- 9, city: the port, the cranes, the orange horizon of the background in the puddles.
- 12, the moment to show a friend: the first bolt with its branches and the puddles lighting after it (about 2.8 s).

## Weak points

- The background already has a painted bolt that never goes away. It cannot be removed from a piece.
- The new bolt is painted over the background, so it can pass in front of a crane or the container stack.
- The puddles do not mirror the fighters or the cranes, only the orange of the horizon.
- The sounds were made by numbers and were not listened to.

## Next

Water running along the kerb, and a fighter's step that splashes when it lands in a puddle.

## Repairs (round 2)

- Puddles (`piece.gd` 13 and 14): the seven wide puddles under the feet (58 to 118 px wide in radius, y 372 to 492) are gone. Now three wide ones (radius 80 to 100) lie only along the far edge under the quay (y 360 to 363), and seven small thin films (radius 22 to 30, flatter, 70 % as opaque, no dark rim, one orange glint) are spread where people fight. The rings of the drops stay, a little smaller in a small puddle. Proof: one full picture with two fighters at 4 s and at 9 s of the film, before and after: the floor between and under them reads as wet stone, nothing to walk around. preview.jpg is new (276,277 bytes).
