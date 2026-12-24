# How to build one piece

A piece is one folder, `pieces/<id>/`, with `piece.gd` (and more `.gd` files if you like). Nothing else changes.

1. Read your card, `cards/<id>.md`, then the finished example of its kind: `pieces/_example_boss`, `_example_bonus` or
   `_example_weather`. Read `kit/piece.gd` (for a boss `kit/boss.gd` too), `kit/hero.gd` and `kit/kit.gd`: they are short.
2. `bash kit.sh new <id> <kind>` copies the example. Replace all of it with your own work.
3. Write the storyboard as a comment at the top: what happens, second by second, and what each hit looks like.
4. `bash kit.sh check <id>` until GREEN. It names the file and line of each problem.
5. `bash kit.sh film <id>`, then open `build/<id>/sheet_*.png` and look at every picture.
   `bash kit.sh closeup <id> <second>` shows 24 frames in a row: use it on every hit, landing and pose change.
6. Judge the film against `BAR.md`, fix the worst things, film again. Three passes at least.
7. Copy `build/<id>/preview.jpg` into `pieces/<id>/`, write `pieces/<id>/NOTES.md` (what you made, what you would do next;
   for a boss, the list of poses for the artist), commit only `pieces/<id>/`, and open one pull request.

## The contract

| you write | what it is |
|---|---|
| `info()` | kind, title, city, seconds |
| `start()` | fills `s`, the state |
| `tick(inputs)` | one step of 1/60 s; for a boss, `boss_tick()` |
| `draw(canvas)` | paints the state, never changes it |
| `finished()`, `score()` | written by the kit for a boss |
| `bot(p)` | a simple automatic player; written by the kit for a boss |
| `make_sounds()` | name to samples, made with `Synth`; play one with `play("name")` |

`step`, `save` and `restore` come from the kit. The real game is played online: two computers run the same steps from the
same buttons, and when a button arrives late the game goes back to a saved moment and plays again. So the same inputs must
always give the same result, and everything that changes must be inside `s`.

- **All state in `s`**, as plain data: numbers, strings, vectors, arrays, dictionaries. No objects, no other variables.
- **Chance only through `rand_int` and `rand_float`**, only in tick. In draw use `Kit.noise(n)`.
- **Count time in ticks** (`s.t`), 60 per second. There is no clock and no delta.
- **Type what comes from a dictionary**: `var x: float = s.x`, not `var x := s.x` (Godot refuses the second).
- **Only code in your folder**: no image files, no sound files, no downloads, no brands, no real people. The shared drawings of the kit are
  allowed, through `Kit.Art` (below). No words on the screen beyond a
  number or a short shout.
- A piece cannot use files, network, the system, nodes or the engine: `check` refuses it. It is drawn with
  `canvas.draw_*`, the helpers of `Kit` and `Kit.Art`.

## The shared drawings

`art/props/` and `art/bosses/` hold drawings in the style of the game. A piece may show them, only from `draw` and only through `Kit.Art`:

```gdscript
Kit.Art.put(canvas, "harbour", "crate", Vector2(x, y))                       # a still thing, standing on that point
Kit.Art.put(canvas, "harbour", "crate", Vector2(x, y), Color(3, 3, 3), 1.2)  # the white flash of a hit; 1.2 times the size
Kit.Art.boss(canvas, "cuca", "swipe", ticks, Vector2(b.x, b.y), b.dir)       # one frame of a move: 1 looks right, -1 looks left
```

- The point is on the floor: the middle of the bottom of a thing, the place under the body of a boss. Size 1 is the size of the game.
- To turn or squash something, call `canvas.draw_set_transform(place, angle, scale)` first, draw at `Vector2.ZERO`, then set it back.
- `ticks` is how long the move has been going on. A loop starts again by itself; any other move stays on its last frame.
- **The drawing never decides anything.** Both functions return nothing. Sizes that a rule needs stay written in your code, as now.
- A name that does not exist paints a grey box and `check` is RED with that name. The names are in the `list.json` of each folder.
- Do not change, copy or add files in `art/`. If a drawing is missing or wrong, say so in `NOTES.md` and keep the shape made by code there.

## The numbers of the game

The screen is 960 x 540, y grows downward. A position on the floor is where the feet are: y from 356 (far) to 485 (near).
x from 28 to 932. Height above the floor is a separate number, `z`: draw at `y - z`, with `Kit.shadow` at `y`. Whoever has the
larger y is drawn in front, so sort by y. A fighter is 182 px tall, walks 3.5 px per tick, jumps 88 px high in 38
ticks. A punch lasts 16 ticks and hits on ticks 5 to 7, up to 130 px away. A kick lasts 28, hits on 10 to 13, up to
166 px. A blow reaches 32 px in depth. `Hero.touches(...)` tells you if a blow lands on your thing; `Hero.hurt(h, 0, x)`
knocks a hero back. Do not draw a score or life bars: the stage does.

## A boss

The kit moves the heroes, counts the warnings, lands the blows and keeps the life. You write:

- `moves()`: 5 to 7 attacks. Each warns for 24 ticks or more and has an answer: guard, jump or step away.
- `boss_tick()`: moves `s.boss`, picks an attack and calls `strike(name, x, y, vx, vy)`. The danger is an area of the
  floor; it stands still while it warns, then moves by (vx, vy) and hurts.
- `boss_hurt()`: the weakness. `phase_changed()`: what changes at two thirds and one third of the life.
- `poses()`: the list an artist will redraw later in the style of the game.
- The body must show each attack before it comes, clearly enough to play with the red area on the floor hidden.

`check` plays 24 fights alone and 24 in pairs with a simple bot, the same for every boss: it must win 40 % to 80 % of them.
Tune life, damage and rest, with `s.players` for two. It also puts a hero in the four corners when each warning starts
and looks for an answer that works. Do not try to please the bot by making the fight dull.

## A bonus stage

20 to 30 seconds, plus up to 3 of ending. One or two players. No death: a mistake costs time or points. Everyone must
understand it in two seconds without reading. It ends with a climax and a cheer.

## A party game

A bonus stage where two friends play against each other: same rules, same 20 to 30 seconds, kind `bonus`. It is there to make
people laugh. A child who never saw it wins sometimes; a good player wins most of the time. `bot(p)` plays both sides with
small, human mistakes, so the film shows a real match. With one player, move the rival inside `tick` with `rand_int`, and keep
his points in `s.rival`. Put `"versus": true` in `info()`: the stage then shows one score for each side, in the colour of the fighter. Fighters of the kit have a few poses only: draw what else you need on top or instead, by code.

**Three and four friends.** Add `"players": 4` to `info()` (or 3): the largest number the piece takes. Without it nothing changes: one or two. Then:

- `s.players`, `s.heroes`, `s.score` and `inputs` have one place for each player, and `Hero.CLOTH` and `Hero.TRIM` one colour for each. Write `for i in s.players`, never `1 - i` for "the other one".
- `check` plays the piece with 1, 2, 3 and 4, with random buttons too, and then 24 games with the bot on every place: each place must win at least once.
- `film <id> 3` and `film <id> 4`. The keys for `play` are at the top of `kit/stage.gd`.
- In a game of two against two, both partners get the same points in `s.score`, and a ring on the floor shows who belongs together.
- Fair places: if one starting place is better than another, turn the places with `rand_int` in `start()`. When two blows meet on one tick, see all of them first and only then let them land, or the first number in the loop always wins. The bot takes its character from a wide random number, never from the number of the player. Two fighters may not stand on the same point: one would hide the other. All of this is in the example.
- Keep each fighter in **one** list only. The same dictionary in two lists becomes two fighters after `restore`.
- The worked example is `pieces/_example_party`: the same game for 1, 2, 3 and 4, in one file.

## A weather

`draw()` goes behind the fighters, `draw_front()` before them. Use `view_x` to scroll far things slowly and near things
fast. `light` true draws a cheaper version with the same mood. Never hide a fighter: the players must still read the fight.

## Parallel work

`kit` is the remote of the original repository (`git remote add kit https://github.com/davidluky/brawler-bonus-kit`); `origin` is your fork.
One git worktree per piece (`git worktree add ../piece-<id> -b piece/<id> kit/main`). `kit.sh` finds the Godot of the main
folder. Do not run more than one film at a time per screen, nor more checks at once than you have free processors.

## Drawings

Cards named `art_...` are not pieces: they follow `ART.md` and `bash art.sh`, not this file. Cards named `rig_...` follow `RIG.md` and `bash rig.sh`. Cards named
`city_...` follow `CITY.md` and `bash city.sh`.
