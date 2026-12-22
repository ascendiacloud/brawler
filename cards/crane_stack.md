# crane_stack: Crane stack

**Kind** bonus (a party game for two). **City** `santos`. **Start** `bash kit.sh new crane_stack bonus`

**The idea.** Each player has a small crane that swings a container from side to side. Let it go at the right moment to build the highest tower. A crooked tower sways, and the sea wind blows every few seconds.

**What scores.** Height at the end. A container dropped exactly in place locks the ones below and gives a bonus.

**What cannot happen.** A tower that falls without swaying first. Physics that explode: write simple rules, not a simulation.

**The laugh.** A pelican sits on top of the tower at the worst moment.

**For two, and alone.** `s.score[0]` against `s.score[1]`: the end must show who won with the bodies, not with words. With one player the
piece moves a rival of its own, beatable but alive; keep his points in `s.rival`, never in `s.score`.

**What to look at in the film.** The swing with its slow ends; the landing with dust and a deep sound; the tower bending as one body.
