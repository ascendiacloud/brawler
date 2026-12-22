# soapbox_race: Soapbox race

**Kind** bonus (a party game for two). **City** `porto_alegre`. **Start** `bash kit.sh new soapbox_race bonus`

**The idea.** Two home-made carts go down a steep street, seen from the side with three lanes. Lean to change lane, crouch to run faster, jump the speed bumps. The road is laid by the random numbers of the kit, equal for both.

**What scores.** Distance, coins of paper on the road, and one bump: hitting the other cart from behind makes it spin.

**What cannot happen.** A crash without a sign: every obstacle is seen at least 45 ticks before. A race decided by the start.

**The laugh.** Parts fall off the cart one by one, and it crosses the line as a plank with one wheel.

**For two, and alone.** `s.score[0]` against `s.score[1]`: the end must show who won with the bodies, not with words. With one player the
piece moves a rival of its own, beatable but alive; keep his points in `s.rival`, never in `s.score`.

**What to look at in the film.** Speed: the road and the far city moving at different paces; wheels that wobble; sparks from the brake.
