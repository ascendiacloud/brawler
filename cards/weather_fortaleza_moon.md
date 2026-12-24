# weather_fortaleza_moon: Full moon over the sea

**Kind** weather. **City** `fortaleza`. **Guide** [AGENTS.md](../AGENTS.md), "A weather". **Start** `bash kit.sh new weather_fortaleza_moon weather`. It is a second weather for this city: `pieces/weather_fortaleza/` stays as it is.

**The idea.** A warm night on the beach. A big yellow moon stands over the horizon and lays a road of light on the water, right up to the pavement. The sea does the work: the road breaks and closes again with every wave.

**What happens.** Decided in `tick`, so that all players see it at the same moment.

- **All the time:** the road of light, made of short strokes that swell and shrink at different speeds, narrow far away and wide near the sand.
- **Every 5 to 8 seconds:** a larger wave comes in. Far first, then near: the road bends, breaks in pieces, foam shines on the sand, and the road closes from far to near.
- **Now and then:** a thin cloud passes the moon. Its edge lights up, the road goes dim and comes back. Once in a while one fish jumps inside the road and leaves a ring.
- **The lamp of the street:** two or three moths, and a soft pool of light on the floor.

**The painting.** It shows a sunset, with the sun at (492, 167), about 23 px in radius, just above the line of the sea at y 190. Turn the evening into night with a blue veil over the whole picture, and put your moon exactly over the painted sun, larger than it, so that nothing of the sun is left. The lamp hangs at (875, 37). The palms and the sails stand in front of the sea: the road goes behind them. In a fight the camera moves up to 480 px (`view_x`), and beside the painting stands the same one turned as in a mirror: a thing at `x` is there again at `1920 - x`, less `view_x`.

**The fighters.** They stay as bright as they are now: the veil goes in `draw`, behind them. A thin line of moonlight on the floor beside their feet is welcome.

**The light version.** The veil, the moon and a road of a few strokes. No fish, no moths. `check` asks that it costs less than the full one.

**Sounds.** The slow breath of the sea, and the larger wave.

**What cannot happen.** A second sun. Black instead of blue: at night this city is still warm. A road of light that crosses the palms or lies on the sand. A loop that the eye catches. A fighter who is harder to see than without the weather. More than two flashes in a second.

**How to prove it.** `bash kit.sh check weather_fortaleza_moon` GREEN. Film it, and put one picture of your film beside one of `weather_fortaleza`: somebody who sees both must say at once that they are two different days.

**What to look at in the film.** The larger wave: does the light break and close in the right order? And the first second: is it night, and is it beautiful? The second part of the film shows the light version.
