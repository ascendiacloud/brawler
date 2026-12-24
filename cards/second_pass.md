# second_pass: the five weakest pieces

**Kind** a second look at finished pieces. **Guide** [AGENTS.md](../AGENTS.md) and [BAR.md](../BAR.md). **Start** `git fetch kit`, then one branch per piece from `kit/main`

**The idea.** You made a lot in one day, and all of it works. Now sit down like a stranger, watch everything once, and find out which five a player would like least. Then make those five as good as your best one.

**When.** After [repairs](repairs.md) and after the cards with new drawings (`props_...` and `boss_art_...`), because those change what you will see. If one of these is still open for a piece, leave that piece out of the five.

## 1. Watch and give marks

Film every piece of the table below: `bash kit.sh film <id> 1` and `bash kit.sh film <id> 2`; a weather needs only one film. Copy each result to another place before the next one, because the second film replaces the first.
Whoever gives the marks should not be the one who made the piece, and should not read its `NOTES.md` before. Look at the sheets and at `closeup` of the important moments, not at the code.

Five marks, 0 to 2 each, so 10 is the best. Write the second of the film next to each mark. No second, no mark.

| line of [BAR.md](../BAR.md) | 0 | 1 | 2 |
|---|---|---|---|
| **1**, clear within two seconds | I had to read the card | I understood it after the first mistake | I knew at once what to do |
| **2**, it announces itself | the danger or the chance comes from nowhere | there is a sign, but small or late | I saw it coming every time |
| **4**, weight of a hit | things only disappear | a flash and a sound | stop, flash, lean, break, all together |
| **10**, real things | rectangles and circles | recognisable, but poor | I would take a picture of it |
| **11**, the end | it just stops | a cheer | bigger than the beginning, and I laughed |

For a weather use the lines **3** (where to look), **5** (motion that winds up and settles), **8** (tones and outline like the painting), **9** (it belongs to its city) and **12** (one moment to show a friend), also 0 to 2.

Use the whole scale. If everything gets 8 or 9, the marks are useless: put the pieces in order from best to worst, and start again.

## 2. What you already knew

This comes from your own `NOTES.md`. Read it only after giving the marks, and see whether you agree with yourself.

| piece | the weak point, in your words made short |
|---|---|
| `drum_circle` | A tie is decided by chance, not by who played better. The people at the back stand like a wall. |
| `footvolley` | The far half of the court is only plain lines, and the solo film looks like the film for two. |
| `conveyor` | Now and then a crate is half hidden behind a body. |
| `pine_nuts` | The jays do not punish enough: standing still brings 70 points. |
| `tram` | Waiting: after the light junk, and again when the piano is off the line. The last seconds are watched, not played. The wind of the tram is weak. |
| `kite_duel` | Buttons at random do as well as the bot. The roofs are simple blocks, and low kites make the picture busy. |
| `beach_penalty` | Many matches end in a draw, so there is no winner to laugh with. The dive of the keeper is hard to see. |
| `coconuts` | The nut that is going to fall is hard to notice. If nobody opens the big one, the end is flat. |
| `soapbox_race` | Two carts in one lane cover each other. One figure in four colours stands for a whole crowd. |
| `crane_stack` | The end is louder, but the containers are smaller than at the beginning. |
| `crab_race` | The crab in front covers the rider behind, and the rings cover the claws that they point at. |
| `arm_wrestling` | The three rounds look the same until the last slam. The colour of the arm is hard to read in the middle. |
| `snow_day` | Most hits are worth 1, and nobody sees the full throw, because the bots never use it. |
| `rope_pull` | The first nine beats seem to matter little. When both take the slack together, it is fair but not funny. |
| `kitchen` | Almost four seconds under a ring with nothing to do. Nothing teaches that guard is the way to catch. |
| `carnival_float` | The fight with the macaw is long and repeats itself, and the fighters stand in front of its wings. |
| `capybaras` | In the middle little happens for three or four seconds. |
| `barbecue` | The meat is small, so its two sides are hard to see. |
| `iara` | The wave is thin, the golden moment is small, nothing freezes when she is hit. |
| `cuca` | Heroes, body and pot pile up in one place. The dry lane of the boil may be hard to find. |
| `mula` | Her fire covers the fighters. The skid leaves the picture. The coat is flat. |
| `boitata` | Heroes inside a coil are hidden, and the joints show when the body bunches up. |
| `weather_curitiba` | The cone is a brown ball with scales. |
| `weather_fortaleza` | The sand has no drawn edge like the painting has. The leaning sails are tiny. |
| `weather_porto_alegre` | One does not see where the flowers come from. |
| `weather_rio` | The shot of the cannons is often just outside the picture. |
| `weather_salvador` | The smoke gets lost in front of the yellow awning. The cool phase is flat. |
| `weather_santos` | The puddles mirror only the orange of the horizon. |

The street rivals (`rig_...`), the characters (`art_...`) and the streets (`city_...`) have their own guides and do not take part.

## 3. Make the five weakest better

One piece, one branch, one pull request. For each one:

1. Say in one sentence what a player would complain about. That is what you change, and not ten other things.
2. Choose at most **three** changes, the ones that lift the lowest marks. A new moment is worth more than more detail; less waiting is worth more than a new moment.
3. Work in at least three rounds: film, criticism, change.
4. Somebody who did not work on it gives the five marks again.

Rules may change if the sentence of step 1 asks for it. The title, the kind, the city, the buttons and the length stay. Nothing that was good may get worse: the lines that had a 2 still have a 2.

**How to prove it.** `bash kit.sh check <id>` GREEN, and:

- `NOTES.md` gets a part "Second pass": the sentence, the marks before and after with the seconds, the three changes, and what you tried and threw away.
- **Before and after:** save the new `preview.jpg` as always. In the pull request, "Files changed" shows the old and the new one side by side, so nothing else is needed. For a boss, choose the seconds so that both show the same moments.
- The text of the **first** pull request has the whole table of marks, all 28 pieces, in order. It tells us where to put new drawings.

**What cannot happen.** High marks for everything. A piece made better by adding noise: more sparks, more shaking, more numbers. Marks from memory. A piece that is changed only so that there is a pull request: if only three pieces are weak, improve three, and say so.

**What to look at in the film.** The old and the new film next to each other, without sound, for the first five seconds. If a friend needs to be told which one is new, it is not done yet.
