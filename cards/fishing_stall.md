# fishing_stall: The fishing stall

**Kind** party game for 2, 3 or 4 friends. **City** `fortaleza`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new fishing_stall bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** A stall at a June party: a basin with sand, full of paper fish, each with a ring in its mouth, and four rods with a hook. The gentle hand wins. Almost always.

**How to play.**

- The rod follows the pad, and the hook swings after it, like a pendulum. Hold still, and it calms down.
- Any button lowers the line. If the hook goes through the ring, the fish comes up; lift it slowly, or it slips off.
- On the way to the bucket the others may strike your line with their own.

**Points.** By the colour of the fish, and the player can see it: small ones are easy and cheap, large ones heavy and worth much. The boot is worth nothing but makes everybody laugh.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece: he has patience, but not much luck. |
| 2 | Two rods, one basin. |
| 3 | Three rods. |
| 4 | Four rods around the basin, two at the back and two in front. Lines that touch get tangled, and both must pull in opposite directions to get free. |

**The funny moment.** Two hooks get the same fish. Both pull, it gets longer and longer like chewing gum, tears off, and slaps one of them in the face.

**The end.** The sand begins to move. A very large paper fish rises out of it, with a ring as big as a wheel. All hooks at once: whoever pulls longest is carried over the street by it, waving.

**Drawings.** By code. The fish are flat paper with a fold, a pattern and a button for an eye: clearly toys. `party/lights` over the stall.

**What cannot happen.** Real fish that suffer. A hook that hits a fighter in the body: it only hooks hats and trousers. A pendulum that cannot be calmed. The word or the number on the fish: only colours. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check fishing_stall` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Test it also with a bot that lowers the line without waiting for the hook to calm down: it must catch much less. Films with 2 and with 4.

**What to look at in the film.** The hook: does it swing late, with weight, and come to rest? And the big fish.
