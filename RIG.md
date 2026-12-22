# Making the street rivals move better

The nine rivals of the street are cut-out figures on a skeleton: some 26 bones, 10 to 17 painted pieces, 15 moves. The pieces are good. The motion
is poor: they share one walk, the head never turns, a blow happens in two frames, and nobody gets up with effort. All of it is numbers in a JSON file, so
you can repair it without drawing anything. The figures may be used only to contribute here (`LICENSE`, section 6).

## Paste this into Claude Code

```text
In the brawler-bonus-kit repository, make one street rival move better without asking me anything.
1. If there is no clone yet: gh repo fork davidluky/brawler-bonus-kit --clone. If there is no remote called kit:
   git remote add kit https://github.com/davidluky/brawler-bonus-kit. Then git fetch kit. Take the first card named rig_... in cards/STATUS.md that has no open pull request and no folder in pieces/ (say rig_courier). Then
   git worktree add ../rig-courier -b rig/courier kit/main, enter it, run: bash kit.sh setup
2. Read RIG.md and your card. See the finished example: kit/rig_example.gd writes pieces/_example_rig/walk.json. Run
   bash rig.sh compare _example_rig walk, and look at the film frame by frame.
3. For each move of the card, in its order: bash rig.sh inspect courier <move>, open both pictures and LOOK. Write down what is wrong.
4. Write a script in build/ that makes the keys, in the way of kit/rig_example.gd, and run it with bash rig.sh make build/<script>.gd. It
   writes pieces/rig_courier/<move>.json. Then bash rig.sh check rig_courier until GREEN, bash rig.sh inspect rig_courier <move> to see
   your frames, and bash rig.sh compare rig_courier <move>. GREEN is not enough: work at least three rounds on how it looks.
5. Finish one move before the next. Commit only pieces/rig_courier/ and open one pull request per rival: say per move what got
   better, in which second of the film it shows, and what is still the weakest thing.
Then take the next rival, until I stop you. One agent per rival, each in its own worktree.
```

## The file

`rig/<rival>.json`. x goes forward, **y goes up**, the floor is y = 0, and 4 units are 1 px of the game. All moves run at 60 frames per second.

- `bones`: name, `parent`, `length`, `x`, `y`, `rotation` (degrees, counted from the parent, anticlockwise). `_r` is the near side, `_l` the far side.
- `slots`: the drawing order, back to front. `pieces`: the parts of `rig/<rival>.png` and the meshes that bend with the bones.
- `moves`: `frames`, `pieces` (open hand or fist) and `bones`: per bone, `rotate` keys `{"time": 0.1, "value": 12.5}` in degrees **added to**
  `rotation`, and for the hip `translate` keys `{"time": 0.1, "x": 3, "y": -4}` added to its place. Without a field it is 0. Straight lines between keys.
- `hits`: in which frames a blow hurts (15 to 19) and which point hits. `loops`: the moves that repeat. `walk_px`: how far one cycle of the walk travels.

Frame `n` is at `n / 60` s, and every key sits on a whole frame. A loop has a key at `frames / 60` equal to the one at 0.

`kit/rig.gd` does the mathematics for your script: `pose` and `point` (where a bone is), `world` (its direction), `turn` (the key value for a direction you
want), `reach` (the two angles that put a foot or a hand in a place). Decide where the foot is and let `reach` find the knee; do not guess angles.

## The moves

| move | frames | when the game shows it |
|---|---|---|
| `guard` | 84, loop | standing |
| `walk`, `walk_back` | 40, loop | the frame follows the distance travelled |
| `punch`, `heavy`, `rush` | 39 | 0 to 14 warning, 15 to 19 the blow, 20 to 38 rest. The warning and the rest are stretched, so every frame gets seen |
| `hurt_head`, `hurt_body` | 15 | hit; starts in pain, ends in guard |
| `launched`, `knocked_back` | 16 | in the air, from the hit to the floor; the game carries the body |
| `landing`, `get_up` | 9, 23 | on the floor, then up |
| `brace`, `parry` | 10, 12 | took it standing; blocked it |
| `down` | 52 | not used today: leave it |

## What makes it better

1. **Weight.** The hip leads. It drops before it rises and goes back before it goes forward. Move the hip first, then see what the rest needs.
2. **Order.** Hip, chest, shoulder, elbow, hand: each peaks 1 to 3 frames after the one before. `inspect` prints the peak of each; today they are all in the same frame.
3. **The blow.** Wind up in frames 0 to 11 and hold a little, let the hand travel through 12, 13 and 14 along a curve in front of the body, arrive at 15, press on until 19, and come
   back slowly. Today the hand teleports between 13 and 15, and passes over the face.
4. **The feet.** A foot on the floor belongs to the floor. The heel lands, the toe pushes. In a heavy blow the back heel turns up.
5. **The head** stays level while the chest sways, a little late. It looks at the enemy.
6. **Loose things** (cloth, box, cooler, hair) arrive last and pass the mark once before they stop.
7. **Falling and getting up.** On the floor: hit, a small bounce, rest. Up: roll, a hand on the floor, a knee, push. The hard part takes more frames than the easy part.
8. **Character.** Without colours, by the motion alone, one should know who it is. Your card says who.

`paths.png` from `inspect` is the best judge: one dot per frame. Good motion is an even curve with dots close together where it starts and stops. A corner or a long empty stretch is a snap.

## What you deliver

In `pieces/rig_<rival>/`, one `.json` per move, nothing else. All the bones that had keys must still have them. `start` writes one from the original.

```json
{"character": "courier", "move": "walk", "why": "short tired steps, the box pulls him back", "bones": {"hip": {"rotate": [], "translate": []}}}
```

## What `check` proves

Same frames, bones, lengths, meshes and pieces. The blow lands in the same frames at the same point (4 units, which is 1 px of the game). First and last pose as today, or the
guard (4 units); `walk` and `walk_back` may start as they like, because the game blends into them. Loops close. Knees and elbows bend like the originals. Nothing moves or changes speed
more abruptly than the worst of the nine does in that move. A foot on the floor does not slide more often than today, and no foot goes under it. The files in `rig/` are untouched.

It cannot see beauty: that is your eye, with `inspect` and `compare`. When you believe it is done, look at the film once more and name the worst thing left. Repair that.

If a rule stops an animation that is clearly better, keep the better one out of the folder, and explain it in the pull request.
