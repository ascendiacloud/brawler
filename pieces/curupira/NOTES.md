# Curupira (boss, Curitiba)

Made by Claude (AI).

The red-haired guardian of the forest, in my own look: small, wiry, green as moss, a collar of araucaria needles, a kilt
of bark, a spear cut from a branch, hair that burns like a live fire and big feet that point backward in every pose. He
never walks: he hops sideways and leaves prints, and vaults over your head on the spear when you crowd him.

## The fight

- **spear**: leans far back with the spear drawn (32 ticks), then one long thrust. Answer: guard.
- **root**: lifts one backward heel high and stamps; a line of roots runs along the street. Answer: jump.
- **ambush**, the false trail: he turns to leaves, prints march one way and a bush shakes at that end. He comes from the
  heels' end: a second bush grows there with two eyes in it, then he shoots out low along the lane. Answer: step to
  another lane.
- **nuts** (from phase 2): a pitcher's wind up, pine nuts fall on the marked spots and sprout. Answer: guard.
- **birds** (from phase 2): two fingers in the mouth, a whistle; blue jays dive on the marked spots. Answer: step away.
- **wake** (phase 3): spear planted with both hands, the forest answers: great roots break the street in turns, then jays.

**What wins.** The prints tell the truth read from heel to toe. Hit him in the bush, or as he comes out, and he turns
over in the air, lands on his back with the backward feet kicking, his fire down to embers, and takes double damage for
a while.

**Phases.** At two thirds he beats his chest and the fire doubles; nuts and birds join and the rest between attacks
drops from 46 to 34 ticks. At one third the forest wakes and the rest drops to 24 ticks.

**Defeat.** He laughs, bows, turns to leaves, and an araucaria grows where he stood. A blue jay comes to sit on it.

## Balance

`bash kit.sh check curupira`: GREEN. The simple bot wins 16 of 24 alone (67 %) and 12 of 24 in pairs (50 %).

The first version had the bot winning 1 of 24 alone and 0 of 24 in pairs. In my runs it died first in most fights: he
is out of reach for about 40 % of the fight (vanish, trail and the ambush dash), and the bot never reads the trail, so it
never uses the weakness. I lowered his life (460 to 315 alone, 980 to 700 in pairs) and softened the hits (spear 14 to
12, root 14 to 11, ambush 18 to 14, nuts 12 to 10, birds 14 to 12, wake 17 to 15). Warnings, timing and the attacks are
unchanged. Over 72 fights per mode the bot wins 67 % alone and 60 % in pairs.

## Weak points

- A player who never learns the trail can still win by hitting him between attacks, which is how the bot wins. The
  weakness is a reward, not a must.
- The ambush dash is the hit the bot takes most often; it runs the whole street, so a slow reader loses a lot of life.
- The spear and the fire sometimes overlap a hero who stands close, which hides the hero's head for a moment.
- After the balance change I filmed one fight (one player, won) and looked at the contact sheets; I did not play it with
  a keyboard.

## Next

Make the false trail easier to learn on the first try (a clearer heel mark at the true end), and a short stagger at the
end of the dash so a careful player can punish it.

## Poses for the artist

| name | what the body does | ticks |
|---|---|---|
| intro | prints walk in, a spin of leaves, he stands there, the hair catches fire | 150 |
| idle | crouched on bent knees, weight from heel to heel, hair burning | loop |
| hop | sideways hop, both feet land heel first with the toes behind | 24 |
| vault | plants the spear, turns over the hero | 38 |
| spear | leans back 28, long thrust, holds 8, pulls home | 68 |
| root | one backward foot high for 26, stamps the heel | 72 |
| vanish | arms crossed, spins into leaves | 26 |
| lurk | two eyes and the tips of the fire in a bush | 46 |
| dash | flat and low behind the spear, feet trailing | up to 78 |
| nuts | pitcher's wind up, throws high | 60 |
| whistle | two fingers in the mouth, chest out, the other arm calls | 70 |
| wake | spear planted with both hands, body arched, hair doubled | 150 |
| flat | on his back, backward feet kicking the air, embers | 130 |
| phase | beats his chest, the fire doubles | 60 |
| defeat | laughs 60, bows 40, leaves; an araucaria grows and a blue jay lands on it | 240 |
