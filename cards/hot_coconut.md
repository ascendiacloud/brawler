# hot_coconut: The hissing coconut

**Kind** party game for 2, 3 or 4 friends. **City** `fortaleza`. **Guide** [AGENTS.md](../AGENTS.md), "A party game". **Start** `git fetch kit`, then `bash kit.sh new hot_coconut bonus`. In `info()`: `"versus": true, "players": 4`. `pieces/_example_party` shows how one file serves all of them.

**The idea.** Somebody shook a coconut far too much. Now it hisses, swells and trembles, and nobody wants to be the one who holds it. Pass it on, quickly, but not to someone who throws it straight back.

**How to play.**

- Whoever holds it runs slower. Any blow throws it to the friend in the direction you look; the longer you hold the button, the higher it flies.
- The others can catch it, dodge it, or strike it on in the air.
- The hiss gets higher, the coconut fatter, and drops come out of it: everybody hears and sees how near the bang is, but nobody knows it exactly.

**Points.** The bang takes points from whoever holds it, and gives them to the others. A pass at the last moment, when it already shakes, brings extra.

| friends | how |
|---|---|
| 1 | The rival belongs to the piece: brave at the beginning, nervous near the bang. |
| 2 | Four or five bangs in one match, each one a little faster. |
| 3 | The coconut goes round. Whoever got it last cannot get it back at once. |
| 4 | In the last ten seconds there are two coconuts. |

**The funny moment.** The bang. The one who held it stands there, black and white with coconut, blinks twice, and half a shell slides slowly down over his eyes like a hat.

**The end.** The last coconut swells to the size of a person. Everybody runs in circles. After the bang it rains coconut water, and the winner stands under it with his mouth open.

**Drawings.** `beach/coconut`, `beach/coconut_cracked` for the last seconds, `beach/coconut_open` after the bang, and squash it with the transform while it swells. The foam and the splash by code.

**What cannot happen.** A bang without a warning. A coconut that flies faster than anybody can react. A friend who is always chosen because he stands in the middle. Somebody who only watches for longer than ten seconds. Four fighters in which nobody finds his own: his colour, and a small arrow over his head in the first second and a half.

**How to prove it.** `bash kit.sh check hot_coconut` GREEN with 1, 2, 3 and 4; it also shows how often each place wins with the bot, and the numbers should be close. Test it also with a bot that throws it away at once, always: it must not win more often than the others. Films with 2 and with 4.

**What to look at in the film.** The last second before a bang: do you become nervous, without sound?
