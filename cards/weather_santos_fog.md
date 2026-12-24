# weather_santos_fog: Fog in the harbour

**Kind** weather. **City** `santos`. **Guide** [AGENTS.md](../AGENTS.md), "A weather". **Start** `bash kit.sh new weather_santos_fog weather`. It is a second weather for this city: `pieces/weather_santos/` stays as it is.

**The idea.** Early morning, and the harbour is gone. Behind the quay there is only white, and big shapes that come and go in it: a crane, a chimney, a bow. A ship passes slowly, first as a sound, then as a shadow, then as a wall.

**What happens.** Decided in `tick`, so that all players see it at the same moment.

- **All the time:** three curtains of fog at three depths, each with its own speed. The nearest one stands behind the quay. Where a curtain is thin, the painted cranes appear for a moment.
- **Every 12 to 15 seconds:** a horn. Then a light in the white, then the bow of a large ship, dark and without detail, passing from one side to the other. The fog opens in front of it and closes behind it in slow curls.
- **In between:** a gull comes out of the fog, sits on the iron post on the quay, looks around, and goes back into the white. Small drops hang from the rope and fall.
- **The water:** almost flat, the colour of milk; the wave of the ship reaches the quay a few seconds after it has passed.

**The painting.** It shows a purple storm sky with a painted bolt between x 280 and x 410, y 30 to 160. The fog must cover this sky completely, bolt included, or it will look like a mistake: a pale grey and gold morning over everything above the quay, at about y 300. The tops of the two iron posts are at (77, 296) and (457, 296). The floor is wet and shows orange lights: cover these with a pale veil too. For the gull you may use the drawing `gull` with `Kit.Art.put`. In a fight the camera moves up to 480 px (`view_x`), and beside the painting stands the same one turned as in a mirror: a thing at `x` is there again at `1920 - x`, less `view_x`.

**The fighters.** The fog stays behind the quay. On the street only thin threads, never higher than the ankle. The fighters should look clearer than ever, because everything behind them is pale.

**The light version.** One curtain and the pale sky. The ship still comes, without curls. `check` asks that it costs less than the full one.

**Sounds.** The horn, far away; water against the wall; the gull.

**What cannot happen.** The mist of Curitiba again: that one lies on the lawn, this one is a wall that hides ships. One flat grey rectangle. A horn that frightens: it is far away. A name or a sign on the ship. A loop that the eye catches. A fighter who is harder to see than without the weather. More than two flashes in a second.

**How to prove it.** `bash kit.sh check weather_santos_fog` GREEN. Film it, and put one picture of your film beside one of `weather_santos`: somebody who sees both must say at once that they are two different days.

**What to look at in the film.** The ship: do you feel its size before you see it? And is there any trace of the painted bolt? The second part of the film shows the light version.
