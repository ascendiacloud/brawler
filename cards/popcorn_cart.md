# popcorn_cart: The popcorn cart

**Kind** bonus. **City** `rio`. **Guide** [AGENTS.md](../AGENTS.md). **Start** `bash kit.sh new popcorn_cart bonus`

**The idea.** A popcorn cart with a pot that is much too hot. The lid jumps, the corn explodes, and the street fills up. Send the popcorn into the paper bags of the people who wait, before the whole cart takes off.

**How to play.**

- The lid rises and trembles before each burst. A punch on the lid at that moment sends the burst to the left or to the right, the way you look.
- People hold up their bags on both sides. A full bag closes and its owner walks away happily; another one comes.
- Now and then a hard corn that did not open shoots out, small and dark. Kick it back or guard.

**What scores.** Every popcorn in a bag. A bag filled with one burst counts double. What falls to the floor gives nothing, but it stays there.

**It gets harder in three steps.**

1. One bag at a time, calm bursts.
2. Bags on both sides and at two heights.
3. The pot does not rest any more: short bursts, one after the other, and the popcorn on the floor reaches the knees.

**Two players.** One on each side of the cart. A burst that one sends too far can be sent back by the other, in the air, and is then worth more.

**The funny moment.** Whoever falls disappears in the popcorn. Only two feet can be seen, then a head with popcorn on it. A dove sits on it and starts to eat.

**The end.** The pot swells, everybody covers his ears, one second of silence. Then one single popcorn, as large as the cart, opens slowly out of it. The fighter looks at it, and takes a bite.

**Drawings.** The wheels of the cart may be `party/wheel`. The rest by code: a popcorn has three or four soft lumps and a brown spot, never a white circle.

**What cannot happen.** White dots like snow. A burst without a sign. A floor so full that the feet of the fighters and the hard corn cannot be found. A stage that a player finishes standing still, or by pressing the same button all the time.

**How to prove it.** `bash kit.sh check popcorn_cart` GREEN: 20 to 30 seconds, plus a cheer of up to 3, and the bot scores more than somebody who stands still. Test it also with somebody who punches the lid all the time without waiting: he must score less than half of the bot. Write in `NOTES.md` what each of the three scores.

**What to look at in the film.** The lid: tremble, jump, burst. And the level of the popcorn on the floor from the first second to the last.
