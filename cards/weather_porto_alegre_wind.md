# weather_porto_alegre_wind: The cold south wind

**Kind** weather. **City** `porto_alegre`. **Guide** [AGENTS.md](../AGENTS.md), "A weather". **Start** `bash kit.sh new weather_porto_alegre_wind weather`. It is a second weather for this city: `pieces/weather_porto_alegre/` stays as it is.

**The idea.** The wind that comes over the plains in winter: cold, dry and straight, for three days without a rest. The sky is clean, the light is hard, and everything that is not tied down travels.

**What happens.** Decided in `tick`, so that all players see it at the same moment.

- **All the time:** thin lines of dust and grass low over the street, all in the same direction. The river has short white waves. The wind has a pulse: strong, stronger, a second of rest.
- **Travellers, one every few seconds, each with its own way of moving:** a hat that rolls on its brim, a newspaper without a single letter that opens and folds, a ball of dry grass that jumps, an umbrella turned inside out, a red scarf that swims.
- **A strong gust, every 7 to 10 seconds:** first the far waves, then the trees, then the street. The traveller on the floor takes off. For a moment something gets caught: the scarf wraps around the railing, flutters, comes loose and goes on.
- **Birds:** three of them fly against the wind and do not advance at all.

**The painting.** It shows a sunset over the river, with the sun at (48, 205), the old power station and its chimney at x 732, from y 12 to y 220. The railing runs along the water at about y 305. Make the light colder with a thin blue veil and pull a line of long clouds across the sky. If you put smoke on the chimney, it lies flat in the wind. In a fight the camera moves up to 480 px (`view_x`), and beside the painting stands the same one turned as in a mirror: a thing at `x` is there again at `1920 - x`, less `view_x`.

**The fighters.** Most travellers pass behind them. In front only dust near the floor and, rarely, one leaf. Nothing large may cross a body or a face.

**The light version.** The dust, the waves and one traveller at a time. `check` asks that it costs less than the full one.

**Sounds.** A long wind with a whistle in it that follows the strength of the gust; the paper; the umbrella.

**What cannot happen.** The purple flowers of the other weather of this city. Things that fly in a straight line at one speed. Two travellers of the same kind in a row. Readable words on the paper. A loop that the eye catches. A fighter who is harder to see than without the weather. More than two flashes in a second.

**How to prove it.** `bash kit.sh check weather_porto_alegre_wind` GREEN. Film it, and put one picture of your film beside one of `weather_porto_alegre`: somebody who sees both must say at once that they are two different days.

**What to look at in the film.** The scarf on the railing: caught, fluttering, free. And the order of the gust, from far to near. The second part of the film shows the light version.
