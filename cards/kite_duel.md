# kite_duel: Kite duel

**Kind** bonus (a party game for two). **City** `rio`. **Start** `bash kit.sh new kite_duel bonus`

**The idea.** Two paper kites over the hill, with long tails. The wind changes in gusts that the tails show first. Dive across the other line from above to cut it; a kite that dives too low loses the wind.

**What scores.** Each line cut. Catching the lost kite before it touches the roofs is worth two.

**What cannot happen.** A cut that nobody saw coming. Kites that move like a cursor: they have weight, they lean, they answer late.

**The laugh.** A cut kite falls on the head of its owner, or a dog runs away with it.

**For two, and alone.** `s.score[0]` against `s.score[1]`: the end must show who won with the bodies, not with words. With one player the
piece moves a rival of its own, beatable but alive; keep his points in `s.rival`, never in `s.score`.

**What to look at in the film.** The line as a real curve with slack; the tail following with delay; the kite stalling and catching the wind again.
