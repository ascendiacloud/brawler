# repairs: small repairs to the pieces already sent

**Kind** repairs. **Guide** [AGENTS.md](../AGENTS.md) for pieces, [ART.md](../ART.md) for drawings, [CITY.md](../CITY.md) for streets. **Start** with "First", then any piece you like

**The idea.** These pieces are good, and every line of the code was read. What follows is what the reading found: mostly one wrong line in a
piece that already works. Nothing here asks for a new idea or a rewrite.

**How to work.** One piece, one small pull request: all the items of that piece together, unless the item says two. Where the piece is now decides the branch:

| piece | where to work |
|---|---|
| already in `pieces/` of `kit/main` | `git fetch kit`, then a new branch from `kit/main` |
| `curupira` (#26), `saci` (#33) | push to the branch of the open pull request; the other items of these two come after it is merged |
| `coconuts` (#24), `weather_fortaleza` (#29), `art_capoeira` (#37), `art_grill` (#45), `city_curitiba` (#23) | wait until it is merged, so that the version in the test queue does not change; then a new branch from `kit/main` |

Do **Needed** first; **Nice to have** can wait or be left out. The line numbers are those of the version in brackets; the pieces in `kit/main` are exactly
that version until your first change. Change only `pieces/<id>/`. If you disagree with an item, say why in `NOTES.md` and leave it.

**Proof, for every item.** `bash kit.sh check <id>` is GREEN again, you filmed it and looked, and `NOTES.md` has one line with what the
item asks to prove. Where it says "count" or "matches", use a small script of your own, kept outside the repository.

---

## First: what is still open

**`curupira`** (PR 26, f39c3e5), two things, on the same branch.
1. **The cover.** `preview.jpg` has 628,952 bytes and `check` allows 600,000, so the piece is RED before it runs. Save the same picture smaller:
   `ffmpeg -y -i preview.jpg -q:v 8 smaller.jpg`, look at it, and put it in the place of the old one. If it is still too big, use a larger number after `-q:v`.
2. **The face**, `piece.gd` 838 and 839.
   - *Now:* two marks of white clay on the cheek. Together with the spear they look like the costume of a real people.
   - *Should:* no marks on the face. The fire of the hair, the green skin and the backward feet already say who he is: a creature of the forest.
   - *Proof:* one picture of the face at twice the size, and the last line of `check`, GREEN.

**`saci`** (PR 33, c46a14e): the face, the first item of `saci` under "Needed: bosses". Same branch.

**Six branches without a pull request:** `art/bouncer`, `art/courier`, `art/drifter`, `art/gentleman`, `art/rancher`, `art/rocker`. For each one run `bash art.sh check art_<character>`
and open its pull request. Say which moves you looked at and found nothing to repair; today the branches hold 5, 5, 4, 25, 26 and 19 moves.

---

## The one that repeats: the freeze of a blow skips an event

**What happens.** During a hit-stop `tick` returns early, but `s.t` keeps counting. An event written as `s.t == 1440` never happens if the freeze
covers tick 1440.

**The repair you already wrote.** `kitchen` (PR 47, 615be34), `piece.gd` lines 70 to 74: during the freeze the clock waits too.

```gdscript
if s.hold > 0:
	s.hold -= 1
	s.t -= 1
	return
```

The stage becomes longer by the length of its freezes; `check` tells you if that is too much.

**Proof.** For each event below, make a freeze begin on each of the 8 ticks before it, one run for each. The event must happen in all 8.

| piece | file and line | what is lost today |
|---|---|---|
| `pine_nuts` (PR 18, 4359458) | `piece.gd` 74 to 76, with 96 and 148 | the end: no bell, no winner, both with a basket on the head; or the giant cone never comes |
| `conveyor` (PR 17, 0470abc) | `piece.gd` 70 to 72, with 284 | the double load never becomes solid, and the last seconds are empty. The same change stops the belts from leaving a crate halfway |
| `snow_day` (PR 39, fd39bf4) | `piece.gd` 65 to 67, with 228 | the sound of the avalanche, and both turning to look at it |
| `crane_stack` (PR 34, 728b0ed) | `piece.gd` 92 to 94, with 158 | the whistle before the wind, and the choice of its side |
| `kite_duel` (PR 21, 653be99) | `piece.gd` 73 to 77, with 94 | the bell at the end |
| `tram` (PR 20, 9a4acc5) | `piece.gd` 76 to 79, with 119 | the sound and the shake that announce a tremor. Here remove `s.arrive += 1` when you add `s.t -= 1`, or the tram gets the pause twice |

Three pieces have the same illness but need another cure:

- **`carnival_float`** (PR 48, 1e5275e), `piece.gd` 84 to 86 with 269. The drums rightly never wait, so a good blow just before the drum cancels the
  wings of the macaw. Compare the number of the drum (`s.bar`) with the last one that was tried, not `s.beat == 0`. **Proof:** freeze on each of
  the 5 ticks before that drum; the wings open every time.
- **`cuca`** (PR 16, 5b3523d), `piece.gd` 79 to 82 with 338. A blow on her at the moment a potion lands: it hurts, but there is no splash and no
  puddle. Mark each strike when it has landed, and test `k.t >= m.warn` and not landed yet. **Proof:** hit her on each of the 5 ticks before a landing; there is one
  puddle for each potion, never two.
- **`curupira`** (PR 26, f39c3e5), `piece.gd` 76 to 79 with 363. The same with sprouts and with the roots of the waking forest. The same cure and the same proof.

---

## Needed: bonus stages and party games

**`soapbox_race`** (PR 30, e0c11e4), `piece.gd` 125 and 126.
- *Now:* the winner is who has more points, and equal points give the race to player 1. In a race everybody expects the first over the line to win.
- *Should:* the first cart over the line wins, always. `place` (line 292) already knows who it was. The points on the screen may not say the opposite: let the
  prize at the line settle it. If both leave the ramp on the same tick, the one further ahead is first; if they are level, both cheer.
- *Proof:* 60 matches of two bots: the cart with `place` 1 stands and jumps in all of them and has the higher score. One forced dead heat: two cheers.

**`arm_wrestling`** (PR 36, 2bf36b6), `piece.gd` 208 to 210 and 229 to 230.
- *Now:* two falls out of three can lose the match: 500 + 500 = 1000 against 800 + 300 = 1100.
- *Should:* `champion()` reads `s.wins`, and the points on the screen agree with it.
- *Proof:* that exact match, forced: the one with two falls wins and has more points.

**`kite_duel`** (PR 21, 653be99), `piece.gd` 91 and 317 to 326, with 102.
- *Now:* after the bell the kites that move by themselves can still catch a lost kite, for 400 points, and the winner can change during the ending.
- *Should:* no points after the bell; the winner is decided once and kept in `s`.
- *Proof:* put a lost kite beside a kite right after the bell: the score and the winner do not move.

**`beach_penalty`** (PR 22, 0845ac1), `piece.gd` 145 to 150 and 371.
- *Now:* against the piece's own keeper, holding the button to the end is the best kick: he stands still in 70 % of them, hugs the slipper, and the ball rolls in.
- *Should:* the slipper stays a joke that costs something. Make him jump more often, or make that goal worth less.
- *Proof:* 200 matches alone: a kicker who always holds to the end makes fewer points than one who lets go near full power. Write both numbers.

**`footvolley`** (PR 15, b5680df), `piece.gd` 260 to 264.
- *Now:* a ball played close to the net must climb so steeply that it leaves the top of the screen. Kicked from 100 px high and 15 px before the net, it
  rises to about 630 px.
- *Should:* the ball stays in the picture. It may brush the tape, or land deeper and later.
- *Proof:* the highest point of a kick and of a chest ball played 3, 8, 15 and 30 px before the net: the ball is on the screen in all eight.

**`drum_circle`** (PR 14, 022fd3b), `piece.gd` 200.
- *Now:* equal points are decided by chance, and one drummer gets his foot in the drum without having lost.
- *Should:* a draw looks like a draw: both dance.
- *Proof:* one forced draw, filmed.

**`coconuts`** (PR 24, d1385de), `piece.gd` 104 to 108.
- *Now:* with two players both branches say `palm = k`, so nobody ever crosses to the other palm, although the comment says so.
- *Should:* line 106 sends one nut in each group to the other palm.
- *Proof:* print the list of nuts for two players: each has some on both palms, and the times still leave room for the walk.

**`capybaras`** (PR 49, 8dad0ae), `piece.gd` 343 to 361.
- *Now:* the goose flashes white, is pushed and freezes the game like something that was beaten, and only then flies away.
- *Should:* it is only startled: it honks, drops feathers and flies at once. No flash, no push, no freeze for the goose.
- *Proof:* `closeup` of one goose leaving. The branch and the bicycle keep their weight.

## Needed: bosses

**`saci`** (PR 33, c46a14e): the first item goes to the open pull request, the second to a new one after it is merged.
1. **The face**, `piece.gd` 798 (cap), 835 to 842 (eyes and brows), 850 and 851 (mouth).
   - *Now:* the cap covers the eyes. What is left is a dark face with no eyes and a white band for a mouth.
   - *Why it matters:* old cartoons mocked Black people with exactly that picture. It is surely not what you meant, and the rest of the drawing is
     lively and kind, but a player may see it at first glance. He should be the cleverest one in the street, and look it.
   - *Should:* the cap sits higher, on the hair. Both eyes are always in sight, awake and sly, with brows that play. The grin is one curved line or a dark open smile,
     with no white band. The worried face keeps eyes of a normal size.
   - *Proof:* four still pictures at twice the size, in `NOTES.md` or in the pull request: standing, laughing, throwing the cap, without the cap. Eyes seen in each one, no white band in any.
2. **The storm**, `piece.gd` 683 to 686 with 294.
   - *Now:* he spins the cap on his finger, bareheaded, but a blow does not count double. It teaches the opposite of his weakness.
   - *Should:* bareheaded means double, here too; or he keeps the cap on and spins something else.
   - *Proof:* one blow during the storm: the damage agrees with what is on his head. The share of fights the bot wins, before and after.

**`mula`** (PR 19, b4d60ea), two small pull requests.
1. **The safe corner**, `piece.gd` 190 to 192.
   - *Now:* the danger of the gallop ends early: it reaches from x 69 to 891, and a hero can stand from 28 to 932. In the corner he is never touched, and she still ends tired.
   - *Should:* the gallop reaches both edges; for example, let it hurt until she has stopped.
   - *Proof:* a hero who stands still at x 28 and at x 932 is hit by a gallop that comes at him, and one who changes lane is not.
2. **The bridle**, `piece.gd` 155 with 706 to 711.
   - *Now:* before she breathes fire the flame shrinks and the iron bridle shines: the same sign as "hit me now".
   - *Should:* the bridle shines only when she is tired. The breath gets a sign of its own.
   - *Proof:* the two moments side by side in one picture; nobody would mix them up.

**`cuca`** (PR 16, 5b3523d), `piece.gd` 278 to 280 with 286 to 289.
- *Now:* if the pot explodes just as she loses a third of her life, her roar cancels the 125 ticks in which she takes double, and the player loses the prize.
- *Should:* the prize is paid: first the 125 ticks, then the roar, or the other way round.
- *Proof:* force that blow at both thirds: the dazed time happens in full.

**`boitata`** (PR 38, 39767ec), two small pull requests.
1. **The jump of the danger**, `piece.gd` 261 to 277.
   - *Now:* when the figure of eight begins, the danger leaps from the warned place to the head in one tick, up to about 70 px.
   - *Should:* the danger starts where it warned. Let the head arrive before it begins.
   - *Proof:* start the attack with her at both edges, and write the distance between the head and the warned place on the tick it begins to hurt: no more than one step of the head (about 13 px).
2. **The long absence**, `piece.gd` 150 to 169 with 337.
   - *Now:* to sweep the street she leaves the picture and comes back, and for 4.5 to 5 seconds no blow counts.
   - *Should:* the wait is clearly shorter, or the head can be hit while it is still in the picture.
   - *Proof:* count the longest time in which no blow counts, before and after. Write both numbers.

## Needed: weathers

**`weather_curitiba`** (PR 31, e14b764), `piece.gd` 37 and 48.
- *Now:* the pine nuts fall and lie where the fighters stand, with a shadow and a bounce. They look like something to pick up, or something that hurts.
- *Should:* they fall on the lawn behind the fighters (y under 356). The mist there opens just as well.
- *Proof:* the largest y of any nut in 60 seconds.

**`weather_santos`** (PR 44, d18ef1e), `piece.gd` 13 and 14.
- *Now:* seven wide puddles lie under the feet of the fighters and look like slippery floor, but nothing happens on them.
- *Should:* wet street, not obstacles: small and thin where people fight, wide ones only at the far edge. The rings of the drops stay.
- *Proof:* one full picture with two fighters: nobody would walk around a puddle.

**`weather_rio`** (PR 41, 9d171c6), `piece.gd` 155, with 11 and 36.
- *Now:* a streamer flies up to 430 px but is dropped when its starting point is 260 px outside the screen, so one that is in sight can vanish.
- *Should:* the margin is larger than the longest flight. `SIDE` (line 11) has to grow with it, because it decides where things wrap around.
- *Proof:* scroll `view_x` slowly past a streamer of 430 px in both directions: it leaves by the edge.

## Needed: drawings and street

**`art_capoeira`** (PR 37, 48713b7): 29 of the 33 moves are finished. Four want one more look:

| move | frames | what is left | what it should be |
|---|---|---|---|
| `hurt_head` | 0 and 8 | specks and a black splinter between the fingers | one clean outline for each finger |
| `low_kick_light` | 2 and 8 | a black splinter on the outline of a finger | the same line as in the neighbours |
| `punch_medium` | 1, and a little in 0 | the smear between the locks became a dark block with light scratches; a crumb near the cord | an empty hole between the locks, as in the neighbours; no crumb |
| `walk` | 8, and a little in 6 | specks and black steps between the fingers | one clean outline |

**`art_grill`** (PR 45, 384562c): the size of the body is steady now, and `idle` is finished. In the other five moves some holes of the shorts were filled with black, like outline, and
the black spot moves and blinks. Use the dark green of the cloth, or one of its leaf colours.

| move | frames |
|---|---|
| `attack` | 16 to 22 |
| `get_up` | 0, 11, 20, 22, 23, 24 |
| `walk` | 0, 4, 5, 8 |
| `hurt` | 3, 8, 9, 14 |
| `fall` | 12, 14 |

*Proof for both:* `bash art.sh check` is GREEN, then `bash art.sh compare` at twice the size: play the move and watch only that spot; nothing blinks. One move, one pull request if you like.

**`city_curitiba`** (PR 23, 946d6bc), panels `1.png` and `2.png`, only seam 1-2. Seam 2-3 and panel 3 are finished.
- *Now:* from afar it is far better than before. Up close the big tuft of the pine is cut straight at the seam, above and below; the small tuft has a jagged edge;
  some flowers repeat side by side; the little plant on the curb has a dirty edge.
- *Should:* whole tufts, different flowers, one clean plant.
- *Proof:* `bash city.sh check city_curitiba` is GREEN, and the seam at twice the size in `compare`: you cannot point at it.

---

## Nice to have

One line each. The proof is the usual one: GREEN, a film, and the number or picture in the last column.

| piece | file and line | now | could be | show |
|---|---|---|---|---|
| `snow_day` | `piece.gd` 20, 52, 53 | they start 620 px apart, so every first hit is worth 3 | start closer, or `FAR` larger | share of hits worth 3 |
| `tram` | `piece.gd` 137, 138 | who clears the rails at 14 s waits about 5 s | one more wave of light junk for the fast ones | longest wait |
| `kitchen` | `piece.gd` 135, 370 | 3.6 s with nothing to do before the giant pot | the last throws later | longest wait |
| `kitchen`, `carnival_float`, `coconuts` | 390 to 393; 338 to 341; 141 to 148 | everybody cheers the same when the big last thing got away | a small shrug, then a smile | both endings |
| `carnival_float` | `piece.gd` 293, 294 | before 18 s the macaw cannot lose her last life, and blows do nothing | show that she holds on, or let her fall | film of a fast pair |
| `capybaras` | `piece.gd` 338 | a blow takes the first thing of the list | the nearest one, as in `conveyor` lines 231 to 236 | two things side by side |
| `capybaras` | `piece.gd` 264 | a branch may fall through the nose of a capybara that walked on | a larger distance ahead | smallest distance measured |
| `conveyor` | `piece.gd` 191 | standing still makes 450 points from whole sacks | points only for the side that worked | score of standing still |
| `drum_circle` | `piece.gd` 65, 66 | player 1 plays 2, 4, 6 beats and player 2 plays 3, 5, 7 | the same work for both | beats copied by each |
| `rope_pull` (PR 42, 0e45524) | `piece.gd` 61, 203, 204 | if nobody plays, player 1 wins | nobody wins, both laugh | two idle players |
| `crab_race` (PR 35, 49ab416) | `piece.gd` 90, 155 | a dead heat goes to player 1 | both cheer | one forced dead heat |
| `crab_race` | `piece.gd` 677 with 175, 186 | the ring is gold from 10 to 16 ticks, but full speed is 9 to 12 | gold exactly when it is best | the two ranges |
| `arm_wrestling` | `piece.gd` 187 | equal and both resting: player 1 always wins | chance, with `rand_int` | 20 idle matches |
| `soapbox_race` | `piece.gd` 161 | a second change of lane pressed during the first is lost | keep it until the cart is free | two quick presses |
| `kite_duel` | `piece.gd` 138 to 146 | a kite cut near the end does not return, so the winner may dance without one | the winner always has a kite | cut in the last second |
| `footvolley` | `piece.gd` 154 to 156 | the server may kick before he reaches the ball | he kicks when he is there | a point lost at the net |
| `beach_penalty` | `piece.gd` 18 to 22 | the slowest match takes 32 s before the ending | under 30 | longest match |
| `saci` | `piece.gd` 260 to 263 | from afar he may still choose the kick, and kicks the air | the next trick of the list that reaches | kicks from afar in 24 fights |
| `saci` | `piece.gd` 793, 794 | a rope around the waist | a plain waistband: on him a rope can bring sad pictures to mind | one picture |
| `curupira` | `piece.gd` 168, 169 | the ambush does not reach the far corner | it runs to the edge | a hero who stands in the corner |
| `cuca` | `piece.gd` 254 | the blow on the pot can cross a third of her life without the roar | the roar comes at once | that blow, forced |
| `mula` | `piece.gd` 202 | on the way back she changes lane in one tick | she crosses over in some ticks | `closeup` of the turn |
| `boitata` | `piece.gd` 56, 150 to 169 | the burning body hurts in the sweep but not at other times | dim the fire when it is harmless | the two states side by side |
| `weather_curitiba` | `piece.gd` 213 | the breath leaves at standing height even when the fighter is down | no breath while he is down | one picture |
| `weather_porto_alegre` (PR 25, d858368) | `piece.gd` 42, 64 | a gust to the left also crosses from left to right | it crosses the way it blows | film of one gust each way |
| `weather_salvador` (PR 27, 14ca8c3) | `piece.gd` 309 to 317 | the insects are a high tone, 4300 Hz, at every cloud | lower and softer | listen with headphones |
| `weather_fortaleza` (PR 29, ca0a07d) | `piece.gd` 30, 78 | the hat rolls where people fight and looks like something to pick up | it passes behind them | one picture |

**What cannot happen.** A repair that changes how the piece feels. A second new idea in the same pull request. A proof that was not looked at.

**What to look at in the film.** First the second where the defect was. Then the whole film once more: it should be the same piece, only without the stumble.
