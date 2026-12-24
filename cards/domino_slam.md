# domino_slam: The domino table

**Kind** party game for 2, 3 or 4 friends. **City** `santos`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new domino_slam bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** An old table on the quay, four chairs, and the only sound that counts: the domino slammed on the wood. Whoever finds the matching stone first and slams it wins the round. The table suffers.

**How to play.**

- In the middle lies a stone with dots. Everybody has three in front of him, seen by all, for PUNCH, KICK and JUMP, in this order.
- Which of yours has the same number of dots as one end of the row? Slam it, before the others do.
- The wrong one: it jumps back into your hand and you sit there for a second, with everybody looking at you. If none of yours fits, press guard, and you get a new one.

**Points.** The first right one gets the most, the second one a little. Both ends right with one stone is a double, and then the table jumps.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece: an old man who seems to be asleep and is right very often. |
| 2 | Two at the table, face to face. |
| 3 | Three. The fourth chair belongs to a cat. |
| 4 | Four, one on each side. The row grows around the corner, like in the real game. |

**The funny moment.** Every slam makes the table jump: the cups hop, the stones of the others turn over, the cat lands on its feet somewhere else and pretends that nothing happened.

**The end.** The last stone is slammed by everybody at the same time. A crack runs through the table, slowly. Everybody lifts his cup. Then it falls apart, and the cat sits on what is left.

**Drawings.** By code. The camera comes close: the table fills the lower half of the picture, and the fighters sit around it. The dots are large, and up to six, as on every domino.

**What cannot happen.** Dots that must be counted: arrange them as on a real stone, so that one look is enough. A round without an answer for anybody. Money on the table. A person who seems to be real. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check domino_slam` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Give the bots a human time to think, different for each stone. Test it also with one that slams at random: it must come last. Films with 2 and with 4.

**What to look at in the film.** One slam, frame by frame: the arm goes up, the stone, the table, the cups, the cat. In this order.
