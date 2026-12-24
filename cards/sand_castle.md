# sand_castle: The castle and the tide

**Kind** bonus. **City** `fortaleza`. **Guide** [AGENTS.md](../AGENTS.md). **Start** `bash kit.sh new sand_castle bonus`

**The idea.** A sand castle, a proud one, very close to the water. The tide comes up. Between two waves there is time to build; when the wave comes, somebody has to stand in front of it.

**How to play.**

- Kick wet sand towards the castle: a tower grows, or a wall is repaired. Where it is needed, the sand is dark and slides down.
- The next wave is seen far out, with its height and its side. Stand in front of the castle on that side and hold guard: the wave breaks on you and only wets it.
- A crab, a ball or a gull comes by between the waves. Punch the ball back before it hits the tower.

**What scores.** At the end of every wave: each tower that still stands. Extra for a tower that was never damaged. The flag on top is worth most.

**It gets harder in three steps.**

1. Small waves, always from the same side, much time to build.
2. Waves from both sides. One of them is false: it dies on the sand before it arrives.
3. The sea draws back very far. Everybody on the beach stops. One large wave comes.

**Two players.** One builds while the other holds, and they change. A large wave needs both, one beside the other.

**The funny moment.** After a wave the fighter still stands there with guard up, seaweed on his head and a small fish in his trousers. The fish looks out.

**The end.** The large wave covers everything, the picture is only foam for a moment, and then the water goes away. What the player saved is still standing, and the crab moves in and waves from the highest window.

**Drawings.** `beach/shell`, `beach/ball`, `beach/gull`, `beach/crab_red` (drawn with a saddle: use it small and far away, or draw your own small crab). The castle by code: wet and dry sand, towers made with a bucket.

**What cannot happen.** A castle that jumps from whole to broken: sand slides, slowly, from the top. A wave that nobody saw coming. An animal that is hit: the crab and the gull go away by themselves. A stage that a player finishes standing still, or by pressing the same button all the time.

**How to prove it.** `bash kit.sh check sand_castle` GREEN: 20 to 30 seconds, plus a cheer of up to 3, and the bot scores more than somebody who stands still. Test it also with somebody who only builds, and with somebody who only holds guard: both must score less than the bot. Write in `NOTES.md` what each of the three scores.

**What to look at in the film.** The wave: far, near, on the body, back over the sand. And the towers after it: can you see which part was protected?
